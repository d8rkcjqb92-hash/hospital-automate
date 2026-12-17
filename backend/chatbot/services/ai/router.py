"""
Chooses the provider: local first, then cloud if a hospital's operator turned
it on and the question may leave the network. If none answers, the caller
falls back to a reply written from hospital data.
"""
from __future__ import annotations

import logging
import time
from dataclasses import dataclass
from typing import Iterator

from django.conf import settings
from django.core.cache import cache

from chatbot.services.ai.client import ProviderClient, ProviderError
from chatbot.services.ai.config import ProviderConfig, configured_providers
from chatbot.services.ai.connection import Cancellation
from chatbot.services.ai.prompt import Prompt

logger = logging.getLogger(__name__)

RETRY_DELAY_SECONDS = 0.2
# A provider that just failed is skipped for this long, so every chat does not wait for it.
COOLDOWN_SECONDS = 30
HEALTH_CACHE_SECONDS = 30


@dataclass(frozen=True)
class Chunk:
    text: str
    provider: str
    model: str


def _cooldown_key(config: ProviderConfig) -> str:
    return f"chatbot:ai:cooldown:{config.name}"


def _candidates(prompt: Prompt) -> list[ProviderConfig]:
    return [
        config for config in configured_providers()
        if prompt.allowed_for(config) and not cache.get(_cooldown_key(config))
    ]


def ai_can_answer(prompt: Prompt) -> bool:
    return bool(_candidates(prompt))


def ai_is_available() -> bool:
    """Whether a provider answers its health check (cached briefly). Says nothing about which one."""
    for config in configured_providers():
        key = f"chatbot:ai:health:{config.name}"
        healthy = cache.get(key)
        if healthy is None:
            healthy = ProviderClient(config).is_healthy()
            cache.set(key, healthy, HEALTH_CACHE_SECONDS)
        if healthy:
            return True
    return False


def stream_answer(prompt: Prompt, cancelled: Cancellation) -> Iterator[Chunk]:
    """
    The first provider that starts answering keeps the answer. A failure
    before its first word is retried, then passed to the next provider; a
    failure after it is raised, because a second model cannot finish the
    first one's sentence.
    """
    for config in _candidates(prompt):
        for attempt in range(settings.CHATBOT_AI_RETRIES + 1):
            if cancelled():
                return
            started = False
            try:
                for text in ProviderClient(config).stream(prompt.messages_for(config), cancelled):
                    started = True
                    yield Chunk(text, config.name, config.model)
                if started or cancelled():
                    return
                raise ProviderError("empty answer")
            except ProviderError as exc:
                if cancelled():
                    return
                logger.warning("chatbot: %s provider failed (%s), attempt %d", config.name, exc, attempt + 1)
                if started:
                    raise
                if not exc.retryable:
                    break
                time.sleep(RETRY_DELAY_SECONDS)
        cache.set(_cooldown_key(config), True, COOLDOWN_SECONDS)
    raise ProviderError("no provider answered")
