"""Chatbot AI providers, read from CHATBOT_* settings. AI_SCRIBE_* settings are never used here."""
from __future__ import annotations

import ipaddress
import logging
import re
from dataclasses import dataclass, field
from urllib.parse import urlsplit

from django.conf import settings

logger = logging.getLogger(__name__)

LOCAL = "local"
CLOUD = "cloud"
# Names that only resolve inside a private network.
_PRIVATE_SUFFIXES = (".local", ".internal", ".lan", ".localhost")
_METADATA_HOSTS = frozenset({"metadata", "metadata.google.internal", "instance-data", "instance-data.ec2.internal"})
_NUMERIC_HOST = re.compile(r"(?:(?:0x[0-9a-f]*|\d+)\.)*(?:0x[0-9a-f]*|\d+)")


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


def is_private_address(value: str) -> bool:
    """Whether an IP address is inside the hospital's own network."""
    try:
        address = ipaddress.ip_address(value.split("%")[0])
    except ValueError:
        return False
    address = getattr(address, "ipv4_mapped", None) or address
    # Link-local is excluded: 169.254.169.254 is a cloud metadata service.
    return (address.is_private or address.is_loopback) and not (address.is_link_local or address.is_unspecified)


def is_listed_host(host: str) -> bool:
    """Whether the operator vouched for this host in CHATBOT_LOCAL_ALLOWED_HOSTS."""
    return host.lower() in {allowed.lower() for allowed in settings.CHATBOT_LOCAL_ALLOWED_HOSTS}


def is_private_host(url: str) -> bool:
    """
    Whether ``url`` is written as a place inside the hospital's own network: a
    loopback or private address, a single-label name (a Docker service), a
    private suffix, or a listed host. What a name really points to is checked
    when connecting (client.py), because DNS can say something else by then.
    """
    # Libraries disagree about these, so "evil.com\@10.0.0.1" could mean two hosts.
    if not url.isascii() or re.search(r"[\s\\@]", url):
        return False
    try:
        parts = urlsplit(url)
        host = (parts.hostname or "").lower().rstrip(".")
        port_is_valid = parts.port is None or parts.port > 0
    except ValueError:
        return False
    if parts.scheme not in ("http", "https") or not host or not port_is_valid:
        return False
    if is_listed_host(host):
        return True
    if host in _METADATA_HOSTS:
        return False
    if ":" in host or _NUMERIC_HOST.fullmatch(host):
        # Only the plain form of an address: 134744072 and 0x08080808 are 8.8.8.8 too.
        return is_private_address(host)
    return "." not in host or host.endswith(_PRIVATE_SUFFIXES)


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
