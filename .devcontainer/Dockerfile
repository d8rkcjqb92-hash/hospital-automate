# Dev container for Hospital Automate in GitHub Codespaces.
# Python 3.12 matches backend/Dockerfile and CI; Node 24 comes from the
# devcontainer feature in devcontainer.json (CI uses Node 24 as well).
FROM mcr.microsoft.com/devcontainers/python:1-3.12-bookworm

# PostgreSQL client matching the postgres:16 service: pg_dump refuses to dump a
# server newer than itself, and Debian bookworm only ships version 15.
ARG PG_MAJOR=16

# libmagic1: python-magic sniffs uploaded files. lsof: scripts/dev.sh finds
# port owners with it. redis-tools: redis-cli. unzip/xz-utils/zip: Flutter
# and Android SDK installers (scripts/codespaces/install-flutter.sh).
# The base image ships a Yarn apt source whose signing key has expired
# (NO_PUBKEY 62D54FD4003F6525), which makes `apt-get update` exit non-zero.
# Yarn is not used here, so drop that source before updating.
RUN export DEBIAN_FRONTEND=noninteractive \
    && (grep -rl "dl.yarnpkg.com" /etc/apt/sources.list.d 2>/dev/null | xargs -r rm -f) \
    && apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl gnupg lsof libmagic1 gettext redis-tools unzip xz-utils zip \
    && install -d /usr/share/postgresql-common/pgdg \
    && curl -fsSL -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc \
    && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt bookworm-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends "postgresql-client-${PG_MAJOR}" \
    && rm -rf /var/lib/apt/lists/*
