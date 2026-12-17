"""Retention of chat messages, which hold health information."""

from datetime import timedelta

from celery import shared_task
from django.conf import settings
from django.db.models import Q
from django.utils import timezone


@shared_task
def purge_old_conversations():
    """
    Erase chats a user deleted, after CHATBOT_DELETED_RETENTION_DAYS, and, when
    the hospital has set CHATBOT_RETENTION_DAYS (0 keeps them), chats unused for
    that long. Returns the number of conversations erased.
    """
    from chatbot.models import ChatConversation

    now = timezone.now()
    deleted_before = now - timedelta(days=settings.CHATBOT_DELETED_RETENTION_DAYS)
    expired = Q(is_active=False) & (
        Q(deleted_at__lt=deleted_before)
        # Deleted before deleted_at existed.
        | Q(deleted_at__isnull=True, updated_at__lt=deleted_before)
    )
    if settings.CHATBOT_RETENTION_DAYS > 0:
        expired |= Q(updated_at__lt=now - timedelta(days=settings.CHATBOT_RETENTION_DAYS))
    _, per_model = ChatConversation.objects.filter(expired).delete()
    return per_model.get("chatbot.ChatConversation", 0)
