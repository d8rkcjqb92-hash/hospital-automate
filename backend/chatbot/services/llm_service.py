"""
LLM caller for the chatbot — reuses AI_SCRIBE_* settings so no new keys are needed.
Returns plain-text chat replies (not JSON structures like the clinical scribe).
"""
from __future__ import annotations

import logging
import time
from dataclasses import dataclass
from typing import Optional

import requests
from django.conf import settings

logger = logging.getLogger(__name__)

PROVIDER_UNAVAILABLE = (
    "I'm sorry, I'm having trouble connecting to the AI service right now. "
    "Please try again in a moment, or contact the hospital helpdesk."
)

# Keep the last N turns to fit in the context window economically.
_MAX_HISTORY_TURNS = 10


@dataclass
class LLMReply:
    text: str
    provider: str = ""
    model: str = ""
    latency_ms: int = 0
    is_fallback: bool = False


def _get_settings() -> tuple[str, str, str, int]:
    """Return (api_key, base_url, model, timeout_seconds)."""
    api_key = getattr(settings, "AI_SCRIBE_API_KEY", "")
    base_url = getattr(settings, "AI_SCRIBE_LLM_BASE_URL", "https://api.openai.com/v1").rstrip("/")
    model = getattr(settings, "AI_SCRIBE_MODEL", "gpt-4o-mini")
    timeout = int(getattr(settings, "AI_SCRIBE_LLM_TIMEOUT_SECONDS", 30))
    return api_key, base_url, model, timeout


def _build_messages(
    system_prompt: str,
    history: list[dict],
    user_message: str,
) -> list[dict]:
    messages = [{"role": "system", "content": system_prompt}]
    # Trim to last _MAX_HISTORY_TURNS user+assistant pairs.
    trimmed = history[-(2 * _MAX_HISTORY_TURNS):]
    messages.extend(trimmed)
    messages.append({"role": "user", "content": user_message})
    return messages


def call_llm(
    system_prompt: str,
    history: list[dict],
    user_message: str,
) -> LLMReply:
    """
    Call the configured OpenAI-compatible LLM endpoint and return a plain-text reply.
    Falls back to a friendly error message rather than raising an exception.
    """
    api_key, base_url, model, timeout = _get_settings()

    allow_mock = getattr(settings, "AI_SCRIBE_ALLOW_MOCK_PROVIDERS", False)
    if not api_key and allow_mock:
        return _mock_reply(user_message)

    if not api_key:
        logger.warning("chatbot: AI_SCRIBE_API_KEY not configured — returning unavailable message")
        return LLMReply(text=PROVIDER_UNAVAILABLE, is_fallback=True)

    messages = _build_messages(system_prompt, history, user_message)
    payload = {
        "model": model,
        "messages": messages,
        "temperature": 0.4,
        "max_tokens": 512,
    }
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }

    start = time.time()
    try:
        resp = requests.post(
            f"{base_url}/chat/completions",
            json=payload,
            headers=headers,
            timeout=timeout,
        )
        resp.raise_for_status()
        data = resp.json()
        text = data["choices"][0]["message"]["content"].strip()
        latency_ms = int((time.time() - start) * 1000)
        return LLMReply(
            text=text,
            provider="openai_compatible",
            model=model,
            latency_ms=latency_ms,
        )
    except requests.exceptions.Timeout:
        logger.warning("chatbot: LLM call timed out after %ss", timeout)
        return LLMReply(text=PROVIDER_UNAVAILABLE, is_fallback=True)
    except requests.exceptions.RequestException as exc:
        logger.warning("chatbot: LLM request failed: %s", exc)
        return LLMReply(text=PROVIDER_UNAVAILABLE, is_fallback=True)
    except (KeyError, IndexError, ValueError) as exc:
        logger.warning("chatbot: unexpected LLM response shape: %s", exc)
        return LLMReply(text=PROVIDER_UNAVAILABLE, is_fallback=True)


def _mock_reply(user_message: str) -> LLMReply:
    """Dev/test stub — returns a canned reply without hitting any API."""
    return LLMReply(
        text=(
            "Hello! I'm the Hospital AI Assistant (development mode). "
            "I can help you with appointments, finding doctors, billing, and general hospital information. "
            f"You said: '{user_message[:80]}'. How can I assist you today?"
        ),
        provider="mock",
        model="mock",
        latency_ms=10,
        # No real model answered, so callers may substitute a data-grounded reply.
        is_fallback=True,
    )
