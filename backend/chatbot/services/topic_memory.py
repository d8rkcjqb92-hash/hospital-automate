"""
A short follow-up ("and which doctor is that with?") keeps the topic of the
question before it. Only the topic is carried, never data: the answer is read
again with the caller's own permissions, so nothing is shown that a fresh
question would not show.
"""
from __future__ import annotations

import re

from chatbot.models import ChatGeneration
from chatbot.services.access import ChatActor
from chatbot.services.intent_service import Intent

MAX_FOLLOW_UP_WORDS = 10

# Read-only lists. Booking, cancelling and rescheduling are never carried over: they need their own words.
CARRIED_INTENTS = frozenset({
    Intent.CHECK_APPOINTMENT, Intent.BILLING_STATUS, Intent.PRESCRIPTION_HISTORY, Intent.LAB_RESULTS,
    Intent.QUEUE_STATUS, Intent.MY_PATIENTS, Intent.CARE_TASKS, Intent.MEDICINE_STOCK,
    Intent.BLOOD_REQUESTS, Intent.BLOOD_INVENTORY,
})
_OPENS_A_FOLLOW_UP = re.compile(r"^\s*(?:and|also|then|ok(?:ay)?|what\s+about|how\s+about)\b", re.I)
_POINTS_BACK = re.compile(r"\b(?:that|this|those|these|it|them|same|one)\b", re.I)


def _looks_like_follow_up(message: str) -> bool:
    if len(message.split()) > MAX_FOLLOW_UP_WORDS:
        return False
    return bool(_OPENS_A_FOLLOW_UP.search(message) or _POINTS_BACK.search(message))


def carry_topic(actor: ChatActor, conversation_id, message: str, intent: str) -> str:
    """``intent``, unless the message is a bare follow-up to a records question of this caller's own chat."""
    if intent != Intent.UNKNOWN or conversation_id is None or not _looks_like_follow_up(message):
        return intent
    earlier = (
        ChatGeneration.objects.filter(
            conversation_id=conversation_id, conversation__user=actor.user,
            conversation__hospital_id=actor.hospital_id, status=ChatGeneration.Status.COMPLETED,
        )
        .select_related("user_message").order_by("-started_at").first()
    )
    if earlier is None or earlier.user_message.intent not in CARRIED_INTENTS:
        return intent
    return earlier.user_message.intent
