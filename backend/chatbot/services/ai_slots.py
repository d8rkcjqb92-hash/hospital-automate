"""The limit on simultaneous model calls, held across all web workers by the database."""
from __future__ import annotations

from datetime import timedelta

from django.conf import settings
from django.db.models import Q
from django.utils import timezone

from chatbot.models import ChatAiSlot, ChatGeneration

# Added to the longest possible call before an unreturned slot is taken back.
EXPIRY_MARGIN_SECONDS = 30


def _create_missing(limit: int) -> None:
    if ChatAiSlot.objects.filter(number__lt=limit).count() < limit:
        ChatAiSlot.objects.bulk_create([ChatAiSlot(number=n) for n in range(limit)], ignore_conflicts=True)


def claim(generation: ChatGeneration) -> bool:
    """Take a free slot for this answer. False when every slot is in use."""
    limit = settings.CHATBOT_MAX_ACTIVE_AI_REPLIES
    _create_missing(limit)
    now = timezone.now()
    longest_call = settings.CHATBOT_AI_TOTAL_TIMEOUT_SECONDS + settings.CHATBOT_AI_READ_TIMEOUT_SECONDS
    expires_at = now + timedelta(seconds=longest_call + EXPIRY_MARGIN_SECONDS)
    free = ChatAiSlot.objects.filter(Q(holder=None) | Q(expires_at__lt=now), number__lt=limit)
    for number in list(free.values_list("number", flat=True)):
        # The condition is checked again inside the UPDATE, so only one of two callers gets it.
        if free.filter(number=number).update(holder=generation.pk, expires_at=expires_at):
            return True
    return False


def release(generation: ChatGeneration) -> None:
    ChatAiSlot.objects.filter(holder=generation.pk).update(holder=None, expires_at=None)
