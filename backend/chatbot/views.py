"""
Chatbot API. Full contract, including the event stream: docs/CHATBOT_API.md.

GET    status/                     whether the chat and its AI are available
POST   chat/                       ask, get the whole reply
POST   chat/stream/                ask, get the reply as Server-Sent Events
GET    generations/{id}/           the state of one reply (after a lost connection)
POST   generations/{id}/stop/      stop a reply
GET    conversations/              list and search own conversations
POST   conversations/              start an empty conversation
GET    conversations/{id}/         messages
PATCH  conversations/{id}/         rename
DELETE conversations/{id}/         delete
"""
from functools import partial

from django.conf import settings
from rest_framework import status
from rest_framework.exceptions import APIException, PermissionDenied, ValidationError
from rest_framework.permissions import IsAuthenticated
from rest_framework.renderers import JSONRenderer
from rest_framework.response import Response
from rest_framework.views import APIView

from chatbot.models import ChatConversation, ChatGeneration, HospitalFaq
from chatbot.serializers import (
    ChatMessageSerializer,
    ChatRequestSerializer,
    ConversationListQuerySerializer,
    ConversationSummarySerializer,
    ConversationTitleSerializer,
    HospitalFaqSerializer,
    MessagePageQuerySerializer,
)
from chatbot.services import conversation_service as conversations
from chatbot.services import generations
from chatbot.services.access import ChatActor, resolve_actor, still_allowed
from chatbot.services.ai.router import ai_is_available
from chatbot.services.reply_texts import ENGLISH, LANGUAGES, text
from chatbot.services.turn_service import Question, start_turn
from chatbot.sse import event_stream_response
from users.permissions import IsAdmin, IsHospitalManager, get_request_hospital_id
from users.viewsets import HospitalScopedViewSet
from users.tokens import SESSION_CLAIM


class ChatbotDisabled(APIException):
    status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    default_detail = "The assistant is switched off. Please contact the front desk."
    default_code = "chatbot_disabled"


class ChatbotView(APIView):
    """Signed-in users only, and only while the chatbot is switched on."""

    permission_classes = [IsAuthenticated]

    def initial(self, request, *args, **kwargs):
        super().initial(request, *args, **kwargs)
        if not settings.CHATBOT_ENABLED:
            raise ChatbotDisabled

    def actor_in(self, hospital_id: int | None, language: str = ENGLISH) -> ChatActor:
        """The caller acting in this hospital, or 400 without one and 403 without access."""
        if not hospital_id:
            raise ValidationError({"detail": "Please select a hospital first, then ask again."})
        actor = resolve_actor(self.request.user, hospital_id)
        if actor is None:
            raise PermissionDenied(text(language, "no_access"))
        return actor


class _AskView(ChatbotView):
    throttle_scope = "chatbot"

    def question(self, request, time_limit: float) -> Question:
        serializer = ChatRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        acting = get_request_hospital_id(request)
        if data["hospital_id"] and acting and data["hospital_id"] != acting:
            raise ValidationError({"hospital_id": "The body and the request name different hospitals."})
        actor = self.actor_in(data["hospital_id"] or acting, data["language"])
        token = request.auth if hasattr(request.auth, "get") else {}
        return Question(
            actor=actor, message=data["message"], language=data["language"],
            conversation_id=data["conversation_id"], client_request_id=data["client_request_id"],
            meta=request.META, time_limit=time_limit,
            still_allowed=partial(still_allowed, request.user.pk, actor.hospital_id, token.get(SESSION_CLAIM)),
        )


class ChatView(_AskView):
    """The whole reply in one JSON answer, for clients that do not stream."""

    def post(self, request):
        started, done = {}, {}
        for event in start_turn(self.question(request, settings.CHATBOT_BLOCKING_TIMEOUT_SECONDS)):
            if event.kind == "start":
                started = event.data
            elif event.kind == "done":
                done = event.data
            elif event.kind == "error":
                raise PermissionDenied(event.data["message"])
        return Response({**done, "conversation_id": started["conversation_id"], "intent": started["intent"]})


class ChatStreamView(_AskView):
    """The reply as it is written (text/event-stream)."""

    def perform_content_negotiation(self, request, force=False):
        # "Accept: text/event-stream" is right for this view; errors before the stream are JSON.
        return JSONRenderer(), JSONRenderer.media_type

    def post(self, request):
        question = self.question(request, settings.CHATBOT_AI_TOTAL_TIMEOUT_SECONDS)
        return event_stream_response(start_turn(question))


class GenerationView(ChatbotView):
    """What became of a reply: for a client whose connection broke."""

    def get(self, request, pk: str):
        generation = conversations.get_generation(request.user, get_request_hospital_id(request), pk)
        message = generation.assistant_message
        return Response({
            "generation_id": str(generation.pk), "conversation_id": str(generation.conversation_id),
            "status": generation.status, "message": ChatMessageSerializer(message).data if message else None,
        })


class GenerationStopView(ChatbotView):
    def post(self, request, pk: str):
        generation = conversations.get_generation(request.user, get_request_hospital_id(request), pk)
        generations.request_stop(generation)
        generation.refresh_from_db(fields=["status"])
        stopping = generation.status == ChatGeneration.Status.RUNNING
        return Response({"generation_id": str(generation.pk), "status": "stopping" if stopping else generation.status})


class ConversationListView(ChatbotView):
    def get(self, request):
        query = ConversationListQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        options = query.validated_data
        own = conversations.own_conversations(request.user, get_request_hospital_id(request))
        found = conversations.search(own, options["search"].strip())
        first = (options["page"] - 1) * options["page_size"]
        # One row more than the page tells whether there is another.
        rows = list(conversations.with_summary(found)[first:first + options["page_size"] + 1])
        return Response({
            "conversations": ConversationSummarySerializer(rows[:options["page_size"]], many=True).data,
            "page": options["page"], "has_more": len(rows) > options["page_size"],
        })

    def post(self, request):
        actor = self.actor_in(get_request_hospital_id(request))
        serializer = ConversationTitleSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        conversation = ChatConversation.objects.create(
            user=request.user, hospital_id=actor.hospital_id, title=serializer.validated_data.get("title", "")
        )
        return Response(_summary(conversation), status=status.HTTP_201_CREATED)


def _summary(conversation: ChatConversation) -> dict:
    row = conversations.with_summary(ChatConversation.objects.filter(pk=conversation.pk)).get()
    return ConversationSummarySerializer(row).data


class ConversationDetailView(ChatbotView):
    def _conversation(self, pk: str) -> ChatConversation:
        return conversations.get_conversation(self.request.user, get_request_hospital_id(self.request), pk)

    def get(self, request, pk: str):
        query = MessagePageQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        conversation = self._conversation(pk)
        messages, has_more = conversations.message_page(conversation, **query.validated_data)
        return Response({
            "id": str(conversation.pk), "title": conversation.title, "hospital_id": conversation.hospital_id,
            "started_at": conversation.started_at, "updated_at": conversation.updated_at,
            "messages": ChatMessageSerializer(messages, many=True).data, "has_more": has_more,
        })

    def patch(self, request, pk: str):
        conversation = self._conversation(pk)
        serializer = ConversationTitleSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        title = serializer.validated_data.get("title", "").strip()
        if not title:
            raise ValidationError({"title": "Enter a title."})
        # update(): renaming is not activity, so the list keeps its order.
        ChatConversation.objects.filter(pk=conversation.pk).update(title=title)
        return Response(_summary(conversation))

    def delete(self, request, pk: str):
        conversations.delete_conversation(self._conversation(pk))
        return Response(status=status.HTTP_204_NO_CONTENT)


class ChatbotStatusView(APIView):
    """For the client's "online" mark and notice. Never names a provider, model or address."""

    permission_classes = [IsAuthenticated]

    def get(self, request):
        language = request.query_params.get("language", ENGLISH)
        return Response({
            "enabled": settings.CHATBOT_ENABLED,
            "ai_available": settings.CHATBOT_ENABLED and ai_is_available(),
            "streaming": True,
            "disclaimer": text(language if language in LANGUAGES else ENGLISH, "disclaimer"),
        })


class HospitalFaqViewSet(HospitalScopedViewSet):
    """
    GET/POST/PATCH/DELETE knowledge/ - the hospital's own answers for the chat.
    Only its administrators and managers; every row and write stays in the
    hospitals they belong to (HospitalScopedViewSet).
    """

    queryset = HospitalFaq.objects.select_related("hospital")
    serializer_class = HospitalFaqSerializer
    permission_classes = [IsAdmin | IsHospitalManager]
