"""
Chatbot API views.

POST /api/chatbot/chat/           — send a message, get a reply
GET  /api/chatbot/conversations/  — list the authenticated user's conversations
GET  /api/chatbot/conversations/{id}/  — messages in a conversation
DELETE /api/chatbot/conversations/{id}/ — soft-delete a conversation
"""
import logging

from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from chatbot.models import ChatConversation
from chatbot.serializers import (
    ChatRequestSerializer,
    ChatReplySerializer,
    ConversationDetailSerializer,
    ConversationSummarySerializer,
)
from chatbot.services.response_service import generate_reply
from users.permissions import get_request_hospital_id

logger = logging.getLogger(__name__)


class ChatView(APIView):
    """Main chat endpoint. POST {message, conversation_id?, hospital_id?, language?}.

    Throttled at the 'ai' scope (30/minute) via DEFAULT_THROTTLE_CLASSES in
    DRF settings.  The view does not override throttle_classes so that the
    testing settings can clear them without an ImproperlyConfigured error.
    """

    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = ChatRequestSerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        data = serializer.validated_data
        user_message = data["message"]
        conversation_id = data.get("conversation_id")

        # Resolve hospital_id: body → header → query param.  Never trust client
        # for the actual authorisation check — that happens in generate_reply via
        # user_belongs_to_hospital().
        hospital_id = data.get("hospital_id") or get_request_hospital_id(request)
        if not hospital_id:
            return Response(
                {"detail": "Please select a hospital first, then ask again."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        try:
            hospital_id = int(hospital_id)
        except (TypeError, ValueError):
            return Response({"detail": "Invalid hospital_id."}, status=status.HTTP_400_BAD_REQUEST)

        result = generate_reply(
            user=request.user,
            hospital_id=hospital_id,
            user_message=user_message,
            conversation_id=str(conversation_id) if conversation_id else None,
            language=data["language"],
        )

        reply_serializer = ChatReplySerializer(data=result)
        reply_serializer.is_valid(raise_exception=True)
        return Response(reply_serializer.validated_data, status=status.HTTP_200_OK)


class ConversationListView(APIView):
    """List the requesting user's active conversations."""

    permission_classes = [IsAuthenticated]

    def get(self, request):
        hospital_id = get_request_hospital_id(request)
        qs = ChatConversation.objects.filter(user=request.user, is_active=True).order_by("-updated_at")
        if hospital_id:
            qs = qs.filter(hospital_id=hospital_id)
        serializer = ConversationSummarySerializer(qs[:50], many=True)
        return Response({"conversations": serializer.data})


class ConversationDetailView(APIView):
    """Retrieve or soft-delete a single conversation."""

    permission_classes = [IsAuthenticated]

    def _get_conversation(self, request, pk: str):
        try:
            return ChatConversation.objects.get(
                id=pk,
                user=request.user,
                is_active=True,
            )
        except ChatConversation.DoesNotExist:
            return None

    def get(self, request, pk: str):
        conversation = self._get_conversation(request, pk)
        if conversation is None:
            return Response({"detail": "Not found."}, status=status.HTTP_404_NOT_FOUND)
        serializer = ConversationDetailSerializer(conversation)
        return Response(serializer.data)

    def delete(self, request, pk: str):
        conversation = self._get_conversation(request, pk)
        if conversation is None:
            return Response({"detail": "Not found."}, status=status.HTTP_404_NOT_FOUND)
        conversation.is_active = False
        conversation.save(update_fields=["is_active"])
        return Response(status=status.HTTP_204_NO_CONTENT)
