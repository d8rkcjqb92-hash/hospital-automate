#!/usr/bin/env bash
# Runs once when the Codespace is created (devcontainer.json postCreateCommand).
# Safe to run again: it never overwrites an existing .env, database or venv.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/scripts/codespaces/lib.sh"
cd "$ROOT"

# 1. A minimal .env. Django's development settings refuse to start without
#    DJANGO_SECRET_KEY and GOOGLE_CLIENT_ID. Values that arrive as Codespaces
#    secrets (environment variables) are used as they are and never copied here.
if [ -f .env ]; then
  ok ".env already exists; leaving it untouched"
else
  umask 077
  {
    echo "# Created by scripts/codespaces/post-create.sh for this Codespace only."
    echo "# Git ignores this file. Do not paste real credentials into it; use Codespaces secrets."
    echo "DJANGO_ENV=development"
    if [ -z "${DJANGO_SECRET_KEY:-}" ]; then
      echo "DJANGO_SECRET_KEY=$(python3 -c 'import secrets; print(secrets.token_urlsafe(64))')"
    fi
    if [ -z "${GOOGLE_CLIENT_ID:-}" ]; then
      # A placeholder only satisfies the settings check; Google sign-in will not work with it.
      echo "GOOGLE_CLIENT_ID=codespaces-placeholder.apps.googleusercontent.com"
    fi
  } >.env
  ok "Created .env (no real credentials in it)"
fi

# 2. Frontend packages (exact versions from package-lock.json).
info "Installing frontend packages (npm ci) ..."
npm ci --no-audit --no-fund

# 3. Backend virtualenv and database schema, using the project's own launcher.
#    It waits for nothing: docker-compose.yml starts the app only after
#    PostgreSQL and Redis report healthy.
info "Preparing the backend virtualenv and applying migrations ..."
bash scripts/dev.sh setup

ok "Setup finished."
cat <<'MSG'

Next:
  npm run dev:all                    start Django (8000) and Vite (5173)
  bash scripts/codespaces/verify.sh  check PostgreSQL, Redis, Django, Vite, Celery
  Open the PORTS tab and click the globe next to port 5173.
  Guide: docs/GITHUB_CODESPACES_SETUP_GUIDE.md
MSG
