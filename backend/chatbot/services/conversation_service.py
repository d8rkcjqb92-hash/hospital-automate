"""A user's own conversations, in hospitals they can still use."""
from __future__ import annotations

from uuid import UUID

from django.db.models import Count, OuterRef, Q, QuerySet, Subquery
from django.http import Http404
from django.utils import timezone

from chatbot.models import ChatConversation, ChatGeneration, ChatMessage
from chatbot.services.access import accessible_hospital_ids


def own_conversations(user, hospital_id: int | None) -> QuerySet:
    """
    Conversations this user may open now. Membership is checked on every call:
    chats of a hospital the user has left are hidden, and a request acting in
    one hospital never sees another's.
    """
    hospital_ids = accessible_hospital_ids(user)
    if hospital_id is not None:
        hospital_ids &= {hospital_id}
    return ChatConversation.objects.filter(user=user, is_active=True, hospital_id__in=hospital_ids)


def with_summary(conversations: QuerySet) -> QuerySet:
    last = ChatMessage.objects.filter(conversation=OuterRef("pk")).order_by("-created_at", "-pk")
    return conversations.annotate(
        last_content=Subquery(last.values("content")[:1]), message_count=Count("messages"),
    ).order_by("-updated_at", "-pk")


def search(conversations: QuerySet, words: str) -> QuerySet:
    if not words:
        return conversations
    matching = ChatMessage.objects.filter(content__icontains=words).values("conversation_id")
    return conversations.filter(Q(title__icontains=words) | Q(pk__in=matching))


def _uuid_or_404(value: str) -> UUID:
    try:
        return UUID(str(value))
    except ValueError:
        raise Http404 from None


def get_conversation(user, hospital_id: int | None, conversation_id: str) -> ChatConversation:
    """404 alike for a malformed id, someone else's, another hospital's and a deleted one."""
    conversation = own_conversations(user, hospital_id).filter(pk=_uuid_or_404(conversation_id)).first()
    if conversation is None:
        raise Http404
    return conversation


def get_generation(user, hospital_id: int | None, generation_id: str) -> ChatGeneration:
    generation = (
        ChatGeneration.objects.select_related("assistant_message")
        .filter(pk=_uuid_or_404(generation_id), user=user, conversation__in=own_conversations(user, hospital_id))
        .first()
    )
    if generation is None:
        raise Http404
    return generation


def message_page(conversation: ChatConversation, before: int | None, limit: int) -> tuple[list, bool]:
    """The latest ``limit`` messages (older than ``before``), oldest first, and whether older ones exist."""
    messages = conversation.messages.order_by("-pk")
    if before is not None:
        messages = messages.filter(pk__lt=before)
    rows = list(messages[:limit + 1])
    return list(reversed(rows[:limit])), len(rows) > limit


def delete_conversation(conversation: ChatConversation) -> None:
    """Hide it now; chatbot.tasks.purge_old_conversations erases it after the grace period."""
    ChatConversation.objects.filter(pk=conversation.pk).update(is_active=False, deleted_at=timezone.now())
    # An answer still being written to a deleted chat stops too.
    ChatGeneration.objects.filter(
        conversation=conversation, status=ChatGeneration.Status.RUNNING
    ).update(stop_requested=True)
