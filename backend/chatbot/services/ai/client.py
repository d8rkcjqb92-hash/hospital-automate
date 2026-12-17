"""
Streaming client for any OpenAI-compatible server: Ollama or vLLM serving
MedGemma 2 on the hospital's own network, or a cloud provider.
"""
from __future__ import annotations

import json
import logging
import socket
from typing import Iterator
from urllib.parse import urlsplit

import requests
from django.conf import settings

from chatbot.services.ai.config import ProviderConfig, is_listed_host, is_private_address
from chatbot.services.ai.connection import Cancellation, ReportingAdapter

logger = logging.getLogger(__name__)

HEALTH_TIMEOUT_SECONDS = 2
_RETRYABLE_STATUSES = frozenset({408, 429, 500, 502, 503, 504})


class ProviderError(Exception):
    """The provider gave no usable (or no complete) answer. Messages never hold prompts, keys or bodies."""

    def __init__(self, reason: str, *, retryable: bool = False):
        super().__init__(reason)
        self.retryable = retryable


class ProviderClient:
    def __init__(self, config: ProviderConfig):
        self.config = config

    def _on_connect(self, connected: socket.socket, cancelled: Cancellation) -> None:
        """Nothing is sent before this: a local name that leads outside the network is refused here."""
        host = urlsplit(self.config.base_url).hostname or ""
        if self.config.is_local and not is_listed_host(host) and not is_private_address(connected.getpeername()[0]):
            raise ProviderError("the local address leads outside the network")
        cancelled.attach(connected)

    def _session(self, cancelled: Cancellation) -> requests.Session:
        session = requests.Session()
        adapter = ReportingAdapter(lambda connected: self._on_connect(connected, cancelled))
        session.mount("http://", adapter)
        session.mount("https://", adapter)
        if self.config.is_local:
            # An HTTP(S)_PROXY variable must not carry local traffic out of the network.
            session.trust_env = False
        if self.config.api_key:
            session.headers["Authorization"] = f"Bearer {self.config.api_key}"
        return session

    def is_healthy(self) -> bool:
        """Whether the server answers. Sends no prompt and no patient data."""
        try:
            with self._session(Cancellation()) as session:
                response = session.get(
                    f"{self.config.base_url}/models", timeout=HEALTH_TIMEOUT_SECONDS, allow_redirects=False
                )
        except (requests.RequestException, ProviderError):
            return False
        return response.status_code == 200

    def stream(self, messages: list[dict], cancelled: Cancellation) -> Iterator[str]:
        """
        Text as the model writes it. Raises ProviderError when the answer does
        not arrive whole, and simply ends when it was cancelled.
        """
        payload = {
            "model": self.config.model,
            "messages": messages,
            "stream": True,
            "temperature": settings.CHATBOT_AI_TEMPERATURE,
            "max_tokens": settings.CHATBOT_AI_MAX_TOKENS,
        }
        timeout = (settings.CHATBOT_AI_CONNECT_TIMEOUT_SECONDS, settings.CHATBOT_AI_READ_TIMEOUT_SECONDS)
        try:
            with self._session(cancelled) as session, session.post(
                f"{self.config.base_url}/chat/completions",
                # A redirect could lead from the local server to an outside host.
                json=payload, stream=True, timeout=timeout, allow_redirects=False,
            ) as response:
                if response.status_code != 200:
                    raise ProviderError(
                        f"HTTP {response.status_code}", retryable=response.status_code in _RETRYABLE_STATUSES
                    )
                yield from self._read(response, cancelled)
        except (requests.RequestException, OSError, ValueError) as exc:
            if cancelled():
                return
            # The exception text can hold the URL; its type says enough.
            raise ProviderError(type(exc).__name__, retryable=True) from None

    @staticmethod
    def _read(response: requests.Response, cancelled: Cancellation) -> Iterator[str]:
        finished = False
        # chunk_size=1: hand over each line as it arrives instead of filling a buffer first.
        for line in response.iter_lines(chunk_size=1):
            if cancelled():
                return
            if not line.startswith(b"data:"):
                continue
            body = line[len(b"data:"):].strip()
            if body == b"[DONE]":
                return
            try:
                event = json.loads(body)
                choice = event["choices"][0] if event.get("choices") else {}
                content = (choice.get("delta") or {}).get("content")
            except (ValueError, KeyError, TypeError, AttributeError):
                raise ProviderError("unreadable stream") from None
            if content:
                yield content
            finished = finished or bool(choice.get("finish_reason"))
        if not finished and not cancelled():
            raise ProviderError("stream ended early", retryable=True)
