# GitHub Codespaces implementation report

Date: 2026-12-18. Status: **configuration written and statically checked; not yet run in a
Codespace.** Nothing was committed, pushed, merged or created on GitHub.

## 1. Initial repository condition

See [GITHUB_CODESPACES_AUDIT.md](GITHUB_CODESPACES_AUDIT.md): branch
`ui/redesign-nav-guest-home` (1 ahead / 8 behind `master`), uncommitted chatbot and Vite
changes, no Codespaces files, development settings tied to SQLite and localhost.

## 2. Existing configurations reused

`scripts/dev.sh` (virtualenv, migrations, start/stop/health for Django and Vite),
`npm run dev:*` scripts, `backend/requirements-lock.txt`, the CI versions (Python 3.12,
Node 24, PostgreSQL 16, Redis 7), the Celery queue list from `docker-compose.prod.yml`, the
Flutter version pin in `mobile.yml`, the Vite `/api` proxy (so no backend URL is hard-coded),
`seed_demo`, `.gitignore` (already ignores `.env`).

## 3. New files

| File | Purpose |
|---|---|
| `.devcontainer/devcontainer.json` | Codespaces entry: Compose service, Node 24 and GitHub CLI features, ports 5173/8000, extensions, recommended secrets, 2-core minimum |
| `.devcontainer/Dockerfile` | Python 3.12 image + PostgreSQL 16 client, `redis-cli`, `libmagic`, `lsof` |
| `.devcontainer/docker-compose.yml` | Workspace + `postgres:16-alpine` + `redis:7-alpine` on a private network, no published ports |
| `scripts/codespaces/post-create.sh` | `.env` (never overwritten), `npm ci`, `scripts/dev.sh setup` |
| `scripts/codespaces/celery.sh` | Worker and beat start/stop/status/logs |
| `scripts/codespaces/db-backup.sh`, `db-restore.sh` | `pg_dump`/`pg_restore`; restore needs `--yes` |
| `scripts/codespaces/verify.sh` | PASS/FAIL/SKIP connectivity report |
| `scripts/codespaces/install-flutter.sh` | Opt-in Flutter, JDK 21, Android command-line tools |
| `scripts/codespaces/lib.sh` | Shared helpers |
| `backend/config/settings/codespaces.py` | Pure helpers: forwarded origins/hosts, `DEV_DATABASE_URL` parsing |
| `backend/config/test_codespaces_settings.py` | 15 tests for those helpers |
| `docs/GITHUB_CODESPACES_AUDIT.md`, `..._SETUP_GUIDE.md`, `..._COST_ESTIMATE.md`, `..._SECRETS.md`, `..._IMPLEMENTATION_REPORT.md` | Documentation |

## 4. Existing files modified

| File | Change | Effect elsewhere |
|---|---|---|
| `backend/config/settings/development.py` | Imports the helpers; uses PostgreSQL only when `DEV_DATABASE_URL` is set; appends the exact Codespaces origins/host when `CODESPACES=true` | None on a Mac: SQLite stays the default and the Codespaces lists are empty |
| `vite.config.js` | `host` from `VITE_DEV_HOST` (default `localhost`); `allowedHosts` from `VITE_ALLOWED_HOSTS` (default unchanged) | None unless the variables are set. Your uncommitted `node_modules.nosync` line was preserved |
| `docs/README.md` | One index line | Documentation only |

## 5. Architecture decisions

1. **Dev container Compose with PostgreSQL and Redis sidecars; apps run as processes in the
   workspace container.** Debugging and hot reload work, memory stays low, and no
   Docker-in-Docker is needed. The existing `docker-compose.dev.yml` was not extended
   because, by reading, it cannot work on `master` (section 4 of the audit), it publishes
   database ports, and it runs everything in containers.
2. **`DEV_DATABASE_URL`, not `DATABASE_URL`**, so a normal `.env` on your Mac cannot silently
   switch development to a PostgreSQL that is not running.
3. **Exact origins, no wildcards.** The Codespace's own `https://<name>-<port>.app.github.dev`
   is derived from variables GitHub sets (`CODESPACES`, `CODESPACE_NAME`,
   `GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN`) and validated before use. Vite's allowed
   host is the subdomain pattern `.app.github.dev`; that check is not a security boundary
   because Codespaces ports are private by default.
4. **Browser traffic goes through the Vite proxy** (`/api`), so CORS is not exercised by the
   web app and no Codespaces URL is stored anywhere.
5. **Flutter is opt-in**, not in the image: it would add several GB of billed storage and
   minutes to every creation. Android licences are accepted only with an explicit flag.
6. **2-core minimum** (`hostRequirements`), so the 4-core choice stays yours.
7. The divergence of `ui/redesign-nav-guest-home` from `master` does not matter here:
   infrastructure files do not overlap its 27 UI files.

## 6. Services supported

Django (8000), Vite (5173), PostgreSQL 16, Redis 7, Celery worker and beat, Django admin and
`/api/docs/`, seed data. Not provided: Mailpit (the repo never had it; e-mail goes to the log),
nginx, the production compose stack, an Android emulator, any iOS tooling.

## 7. Tests executed and results

| Check | Result |
|---|---|
| New helper tests (15), standard-library run with a stub for `django.core.exceptions` | **Passed** (15/15). Not yet run under Django's own runner |
| `devcontainer.json` parses as JSON | **Passed** |
| `docker compose -f .devcontainer/docker-compose.yml config` | **Passed** (renders; no container started) |
| `bash -n` on all 7 scripts | **Passed** |
| `py_compile` of `development.py`, `codespaces.py` | **Passed** |
| `node --check vite.config.js` | **Passed** |
| shellcheck | **Not executed** (not installed) |
| Dev container image build and start | **Not executed** (needs a Codespace) |
| `pip install`, `npm ci`, migrations, `manage.py check` on PostgreSQL | **Not executed** |
| Backend test suite (SQLite and PostgreSQL), including the 15 new tests under Django | **Not executed** |
| Frontend `lint`, `test`, `build` | **Not executed** |
| Vite -> Django proxy, CSRF sign-in over the forwarded URL, Vite host check | **Not executed** |
| Redis from Celery, Celery start | **Not executed** |
| Flutter installer, analyze, tests, APK build | **Not executed** |

Why: a Codespace is a billable GitHub cloud resource; creating one needs your explicit
authorization, and the `gh` token currently lacks the `codespace` scope. Running the heavy
checks on the Mac was ruled out by your instructions (5.6 GB of free disk).

**To complete verification** (about 15 minutes in the browser): create the Codespace, wait for
setup, then run `bash scripts/codespaces/verify.sh` and the commands in step 12 of the setup
guide. Report back any FAIL line.

## 8. Remaining limitations

- Unverified in a real Codespace; expect small fixes on first run (image tag, feature
  version, Android command-line tools build number).
- Google sign-in cannot work without per-Codespace origin registration; use demo logins.
- No iOS or emulator; Android only builds APKs.
- `.devcontainer/` is useful only once committed to a branch you can select. Uncommitted
  local work is not in the Codespace.
- Six tracked `.pyc` files and the stale `docker-compose.dev.yml` remain as found.
- `deploy.yml`, `release.yml`, `monitor.yml` and `mobile-integration.yml` were not reviewed.

## 9. Required GitHub account settings

Codespaces enabled for your personal account (default on). Optional: a spending limit or
budget, idle timeout (30 minutes default) and retention (30 days default) under Settings >
Codespaces. No repository permission changes were made or are needed. To let Claude manage
Codespaces from the CLI you would run `gh auth refresh -h github.com -s codespace`.

## 10. Required Codespaces secrets

None required. Optional: see [GITHUB_CODESPACES_SECRETS.md](GITHUB_CODESPACES_SECRETS.md).

## 11. Browser setup

See [GITHUB_CODESPACES_SETUP_GUIDE.md](GITHUB_CODESPACES_SETUP_GUIDE.md).

## 12. Estimated monthly cost

2-core, 10 h/week: $0 (within the free quota). 2-core, 20 h/week: about $4.86. 4-core,
20 h/week: about $20.52. Plus a few cents of storage above the free quota. Rates need
re-verification: [GITHUB_CODESPACES_COST_ESTIMATE.md](GITHUB_CODESPACES_COST_ESTIMATE.md).

## 13. Security considerations

Ports stay private; PostgreSQL and Redis are not published or forwarded; no secrets in Git;
the dev database password is a throwaway for synthetic data only; trusted origins are exact
and validated; restore requires `--yes`; Android licences need an explicit flag; no real
patient data may enter a Codespace. Multi-hospital isolation, authentication and permissions
code was not touched.

## 14. Rollback

New files: remove `.devcontainer/`, `scripts/codespaces/`, `backend/config/settings/codespaces.py`,
`backend/config/test_codespaces_settings.py` and the five `docs/GITHUB_CODESPACES_*.md` files.
Modified files: in `development.py` take out the `from .codespaces import (...)` block, the
`_postgres_database` block and the `_codespaces_origins`/`ALLOWED_HOSTS` block (reverting
the whole file is safe, because it had no other uncommitted change). In `vite.config.js`
take out `EXTRA_ALLOWED_HOSTS` and restore `host: 'localhost'`; do not revert the whole file,
because it holds your uncommitted `node_modules.nosync` change. In `docs/README.md` take out
the Codespaces line. Nothing exists on GitHub to roll back.
