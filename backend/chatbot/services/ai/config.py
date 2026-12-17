"""Chatbot AI providers, read from CHATBOT_* settings. AI_SCRIBE_* settings are never used here."""
from __future__ import annotations

import ipaddress
import logging
from dataclasses import dataclass, field
from urllib.parse import urlsplit

from django.conf import settings

logger = logging.getLogger(__name__)

LOCAL = "local"
CLOUD = "cloud"
# Names that only resolve inside a private network.
_PRIVATE_SUFFIXES = (".local", ".internal", ".lan", ".localhost")


@dataclass(frozen=True)
class ProviderConfig:
    name: str
    base_url: str
    model: str
    # Kept out of repr(), so it cannot end up in a log line or a traceback.
    api_key: str = field(default="", repr=False)

    @property
    def is_local(self) -> bool:
        return self.name == LOCAL


def is_private_host(url: str) -> bool:
    """
    Whether ``url`` points inside the hospital's own network: a loopback or
    private address, a single-label name (a Docker service), a private suffix,
    or a host the operator listed in CHATBOT_LOCAL_ALLOWED_HOSTS.
    """
    host = (urlsplit(url).hostname or "").lower()
    if not host:
        return False
    if host in {allowed.lower() for allowed in settings.CHATBOT_LOCAL_ALLOWED_HOSTS}:
        return True
    try:
        address = ipaddress.ip_address(host)
    except ValueError:
        return "." not in host or host.endswith(_PRIVATE_SUFFIXES)
    # Link-local is excluded: 169.254.169.254 is a cloud metadata service.
    return (address.is_private or address.is_loopback) and not (address.is_link_local or address.is_unspecified)


def _local() -> ProviderConfig | None:
    base_url = settings.CHATBOT_LOCAL_BASE_URL.rstrip("/")
    if not base_url:
        return None
    if not is_private_host(base_url):
        logger.error(
            "chatbot: CHATBOT_LOCAL_BASE_URL is not a private address, so it is not used. "
            "Add its host to CHATBOT_LOCAL_ALLOWED_HOSTS only if it is inside your own network."
        )
        return None
    return ProviderConfig(LOCAL, base_url, settings.CHATBOT_LOCAL_MODEL, settings.CHATBOT_LOCAL_API_KEY)


def _cloud() -> ProviderConfig | None:
    base_url = settings.CHATBOT_CLOUD_BASE_URL.rstrip("/")
    if not (settings.CHATBOT_CLOUD_ENABLED and base_url and settings.CHATBOT_CLOUD_API_KEY):
        return None
    if urlsplit(base_url).scheme != "https":
        logger.error("chatbot: CHATBOT_CLOUD_BASE_URL must use https, so it is not used")
        return None
    return ProviderConfig(CLOUD, base_url, settings.CHATBOT_CLOUD_MODEL, settings.CHATBOT_CLOUD_API_KEY)


def configured_providers() -> list[ProviderConfig]:
    """Usable providers, local first. Empty when the chatbot's AI is switched off."""
    if not settings.CHATBOT_AI_ENABLED:
        return []
    return [provider for provider in (_local(), _cloud()) if provider is not None and provider.model]
