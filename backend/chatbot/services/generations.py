"""
The life of one answer in the database: begin, stop, finish.

Retries, double taps and stop requests may reach different web workers, so the
rules are database constraints and conditional updates, not process memory.
"""
from __future__ import annotations

from dataclasses import dataclass
from datetime import timedelta

from django.conf import settings
from django.contrib.auth import get_user_model
from django.db import IntegrityError, transaction
from django.utils import timezone
from rest_framework import status
from rest_framework.exceptions import APIException, Throttled

from chatbot.models import ChatConversation, ChatGeneration, ChatMessage
from chatbot.services.access import ChatActor
from chatbot.services.conversation_service import openable

Status = ChatGeneration.Status
TITLE_LENGTH = 60
MAX_RUNNING_PER_USER = 2
# Time past the limit on an answer after which its worker must have died.
STALE_MARGIN_SECONDS = 30


class RequestConflict(APIException):
    status_code = status.HTTP_409_CONFLICT
    default_code = "conflict"
    default_detail = "This question is already being answered."


@dataclass(frozen=True)
class Begun:
    generation: ChatGeneration
    # True when this request was answered before: send the saved answer again.
    is_replay: bool = False


def _stale_before():
    return timezone.now() - timedelta(seconds=settings.CHATBOT_AI_TOTAL_TIMEOUT_SECONDS + STALE_MARGIN_SECONDS)


def release_stale(**filters) -> None:
    """Free conversations whose worker died while answering."""
    ChatGeneration.objects.filter(status=Status.RUNNING, started_at__lt=_stale_before(), **filters).update(
        status=Status.INTERRUPTED, finished_at=timezone.now()
    )


def conversation_for(actor: ChatActor, conversation_id) -> ChatConversation:
    """
    The caller's own conversation in this hospital, else a new one. An id of
    another person, another hospital, an earlier role or a deleted chat is
    simply not found.
    """
    if conversation_id is not None:
        own = openable(actor).filter(pk=conversation_id).first()
        if own is not None:
            return own
    return ChatConversation.objects.create(
        user=actor.user, hospital_id=actor.hospital_id, opened_as=actor.opened_as
    )


def _earlier(actor: ChatActor, client_request_id) -> ChatGeneration | None:
    if client_request_id is None:
        return None
    return (
        ChatGeneration.objects.select_related("conversation", "user_message", "assistant_message")
        .filter(user=actor.user, client_request_id=client_request_id).first()
    )


def _refuse_when_busy(actor: ChatActor) -> None:
    if ChatGeneration.objects.filter(user=actor.user, status=Status.RUNNING).count() >= MAX_RUNNING_PER_USER:
        raise Throttled(detail="Please wait for your earlier questions to be answered.")


def _resume(generation: ChatGeneration, actor: ChatActor, message: str) -> Begun:
    """A repeated client_request_id: replay a finished answer, or answer an interrupted question again."""
    conversation = generation.conversation
    in_reach = conversation.hospital_id == actor.hospital_id and conversation.is_active
    if not in_reach or not actor.may_open(conversation.opened_as):
        raise RequestConflict("This request id belongs to another conversation.")
    if generation.user_message.content != message:
        raise RequestConflict("This request id was already used for a different question.")
    if generation.status in (Status.COMPLETED, Status.STOPPED):
        return Begun(generation, is_replay=True)
    if generation.status == Status.RUNNING:
        raise RequestConflict()
    _refuse_when_busy(actor)
    partial = generation.assistant_message
    restarted = ChatGeneration.objects.filter(pk=generation.pk, status=Status.INTERRUPTED).update(
        status=Status.RUNNING, stop_requested=False, assistant_message=None,
        started_at=timezone.now(), finished_at=None,
    )
    if not restarted:
        raise RequestConflict()
    if partial is not None:
        partial.delete()
    generation.refresh_from_db()
    return Begun(generation)


def begin(actor: ChatActor, message: str, intent: str, conversation_id=None, client_request_id=None) -> Begun:
    """Save the question and claim the conversation for one answer."""
    release_stale(user=actor.user)
    try:
        with transaction.atomic():
            # One question of a user at a time passes here, so that the count below is true.
            # no_key: rows that point to the user can still be written meanwhile.
            get_user_model().objects.select_for_update(no_key=True).get(pk=actor.user.pk)
            earlier = _earlier(actor, client_request_id)
            if earlier is not None:
                return _resume(earlier, actor, message)
            _refuse_when_busy(actor)
            conversation = conversation_for(actor, conversation_id)
            user_message = ChatMessage.objects.create(
                conversation=conversation, role=ChatMessage.Role.USER, content=message, intent=intent
            )
            generation = ChatGeneration.objects.create(
                conversation=conversation, user=actor.user, client_request_id=client_request_id,
                user_message=user_message, started_at=timezone.now(),
            )
            if not conversation.title:
                conversation.title = " ".join(message.split())[:TITLE_LENGTH]
            conversation.save(update_fields=["title", "updated_at"])
            return Begun(generation)
    except IntegrityError:
        # A constraint refused the second of two simultaneous requests.
        raise RequestConflict() from None


def finish(
    generation: ChatGeneration, outcome: str, text: str, *, provider: str = "", model: str = "", latency_ms: int | None = None
) -> ChatMessage | None:
    """
    Save the answer once. Returns its message, or None when there is no text
    to keep or another worker already closed this generation.
    """
    message_status = {
        Status.COMPLETED: ChatMessage.Status.COMPLETE, Status.STOPPED: ChatMessage.Status.STOPPED,
    }.get(outcome, ChatMessage.Status.INTERRUPTED)
    with transaction.atomic():
        closed = ChatGeneration.objects.filter(pk=generation.pk, status=Status.RUNNING).update(
            status=outcome, finished_at=timezone.now()
        )
        if not closed:
            return None
        if not text.strip():
            return None
        message = ChatMessage.objects.create(
            conversation_id=generation.conversation_id, role=ChatMessage.Role.ASSISTANT, content=text,
            status=message_status, provider=provider, provider_model=model, latency_ms=latency_ms,
        )
        ChatGeneration.objects.filter(pk=generation.pk).update(assistant_message=message)
        ChatConversation.objects.filter(pk=generation.conversation_id).update(updated_at=timezone.now())
    return message


def request_stop(generation: ChatGeneration) -> None:
    ChatGeneration.objects.filter(pk=generation.pk, status=Status.RUNNING).update(stop_requested=True)


def stop_requested(generation: ChatGeneration) -> bool:
    """True when the user pressed stop, or the generation was closed elsewhere."""
    return not ChatGeneration.objects.filter(pk=generation.pk, status=Status.RUNNING, stop_requested=False).exists()
