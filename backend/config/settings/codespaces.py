"""Helpers for running the development settings inside GitHub Codespaces.

Pure functions of an environment mapping, so they can be tested without
Django being configured. Nothing here trusts a wildcard: a forwarded origin is
built from this Codespace's own name, and only when GitHub says we are in one.
"""

import re
from urllib.parse import unquote, urlparse

from django.core.exceptions import ImproperlyConfigured

# Vite's dev port range (vite.config.js uses strictPort on 5173) and Django.
FRONTEND_PORTS = range(5173, 5200)
BACKEND_PORT = 8000
DEFAULT_FORWARDING_DOMAIN = 'app.github.dev'

# Codespace names are lowercase words, digits and hyphens; a forwarding domain
# is dotted DNS labels. Anything else is not a value to put in a trust list.
_NAME_PATTERN = re.compile(r'^[a-z0-9][a-z0-9-]{0,98}$')
_DOMAIN_PATTERN = re.compile(r'^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$')


def _codespace_identity(env):
    """Return (name, domain) for this Codespace, or None outside one."""
    if env.get('CODESPACES') != 'true':
        return None
    name = env.get('CODESPACE_NAME', '')
    domain = env.get('GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN') or DEFAULT_FORWARDING_DOMAIN
    if not _NAME_PATTERN.match(name) or not _DOMAIN_PATTERN.match(domain):
        return None
    return name, domain


def codespaces_forwarded_origins(env):
    """Browser origins GitHub gives this Codespace's forwarded dev ports."""
    identity = _codespace_identity(env)
    if identity is None:
        return []
    name, domain = identity
    return [f'https://{name}-{port}.{domain}' for port in (*FRONTEND_PORTS, BACKEND_PORT)]


def codespaces_forwarded_hosts(env):
    """Host header Django sees when its own forwarded port is opened directly."""
    identity = _codespace_identity(env)
    if identity is None:
        return []
    name, domain = identity
    return [f'{name}-{BACKEND_PORT}.{domain}']


def database_from_url(url):
    """Django DATABASES entry for a postgres:// URL, or None when url is empty.

    Read from DEV_DATABASE_URL, not DATABASE_URL: a developer's .env copied
    from .env.example already sets DATABASE_URL for production-style runs, and
    development must stay on SQLite unless PostgreSQL is asked for explicitly.
    """
    if not url:
        return None
    parsed = urlparse(url)
    if parsed.scheme not in ('postgres', 'postgresql'):
        # The URL may hold a password, so it is never echoed in the message.
        raise ImproperlyConfigured('DEV_DATABASE_URL must start with postgres:// or postgresql://')
    name = parsed.path.lstrip('/')
    if not name or not parsed.hostname:
        raise ImproperlyConfigured('DEV_DATABASE_URL needs a host and a database name')
    return {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': name,
        'USER': unquote(parsed.username or ''),
        'PASSWORD': unquote(parsed.password or ''),
        'HOST': parsed.hostname,
        'PORT': parsed.port or 5432,
    }
