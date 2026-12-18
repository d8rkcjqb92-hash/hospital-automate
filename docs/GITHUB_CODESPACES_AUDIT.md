# GitHub Codespaces audit

Audit date: 2026-12-18. Scope: can Hospital Automate be developed and tested entirely in
GitHub Codespaces, and what was missing. Everything below was read from the repository;
**nothing was run inside a Codespace** (see
[GITHUB_CODESPACES_IMPLEMENTATION_REPORT.md](GITHUB_CODESPACES_IMPLEMENTATION_REPORT.md)
for what was and was not executed).

## 1. Repository condition

| Item | Finding |
|---|---|
| Checkout inspected | `ui/redesign-nav-guest-home` at `a62d4ca`, pushed to GitHub |
| Relation to `master` | Diverged: 1 commit ahead, 8 behind (`master` = `2673bf2`, 2026-12-17). The 27 files that differ are mobile/web UI only (sidebar, guest home, theme, tests). None is an infrastructure file |
| Uncommitted changes | 11 modified: 4 chatbot sources, 6 tracked `.pyc` files, `vite.config.js` (adds `node_modules.nosync` to the watch ignore list). Untracked: `CLAUDE.md`, two chatbot backend files (`emergency_service.py`, `test_safety.py`), 14 chatbot/E2E reports under `docs/`, `docs/images/`, `node_modules.evicted/` |
| Tracked build output | Six `backend/**/__pycache__/*.cpython-314.pyc` files are committed although `.gitignore` excludes them, so they show as modified after every run. Not touched here |
| Codespaces files before this work | None: no `.devcontainer/`, no Codespaces documentation |
| Local environment | The folder is on an iCloud-synced Desktop; git and Python stall on evicted files (known issue, recorded in `scripts/dev.sh`). A Codespace has no such problem |

**Branch consequence.** A Codespace builds from whichever branch you choose, and that branch
must contain `.devcontainer/`. The new files are therefore only useful once committed to a
branch you can pick (ideally `master`). Uncommitted local work (the chatbot changes) does not
exist in a Codespace until it is committed and pushed.

## 2. Backend

| Item | Finding | Source |
|---|---|---|
| Python | 3.12 (Docker image and CI) | `backend/Dockerfile`, `ci.yml` |
| Django / DRF | Django 6.0.11, DRF 3.18.3 (lock file). `requirements.txt` allows `>=5.2,<6.1` | `backend/requirements-lock.txt` |
| Install source | `backend/requirements-lock.txt` is what CI and the image install | `ci.yml`, `backend/Dockerfile` |
| Settings modules | `base`, `development`, `testing`, `production`, `e2e`; selected by `DJANGO_ENV` or `DJANGO_SETTINGS_MODULE`; default is development | `config/settings/__init__.py`, `manage.py` |
| Development database | **SQLite, hard-coded.** `DATABASE_URL` is read only by production settings; testing can use `TEST_DATABASE_URL` | `development.py`, `production.py`, `testing.py` |
| Required variables | `DJANGO_SECRET_KEY` and `GOOGLE_CLIENT_ID`; development settings refuse to start without them | `development.py` |
| Host / CSRF / CORS | `ALLOWED_HOSTS`: loopback + `DEV_EXTRA_ALLOWED_HOSTS`. CSRF trusted origins: `localhost`/`127.0.0.1` ports 3000, 5173-5199, http only. CORS: loopback regex. A Codespace's `https://<name>-5173.app.github.dev` origin is not trusted | `development.py` |
| Cache / sessions | Local-memory cache in development; Redis is used only as Celery broker and result backend | `development.py` |
| Celery | Broker and result backend from env (default `redis://localhost:6379/0`). **Eager by default** (`CELERY_TASK_ALWAYS_EAGER=True`), so tasks run inline and a worker is optional. Beat uses `DatabaseScheduler`. Queues: `default, notifications, reports, ai_processing, audit, maintenance` | `development.py`, `base.py` |
| Email | Console backend unless `EMAIL_HOST_USER` and `EMAIL_HOST_PASSWORD` are both set | `development.py` |
| Static / media | `STATICFILES_DIRS = backend/static`; media under `backend/media` (git-ignored) | `development.py`, `.gitignore` |
| Health | `/health/`, `/health/live/`, `/health/ready/` | `config/urls.py` |
| Seed data | `manage.py seed_demo --password ...` creates a demo hospital and a login per role | `seed_demo.py` |
| Mailpit | **Not in the repository.** Development prints e-mail to the console, which needs no extra service | n/a |

## 3. Frontend

| Item | Finding |
|---|---|
| Stack | React 19.2, Vite 8.3, Tailwind 4, React Router 7, Vitest 5, Playwright 1.64 |
| Node | `package.json` has no `engines`. CI uses Node 24; Vitest 5/jsdom need Node 22.22+ |
| Scripts | `dev`, `build`, `lint`, `test`, `test:e2e`, plus `dev:all`/`dev:stop`/`dev:status`/`dev:logs`/`dev:setup` that call `scripts/dev.sh` |
| API base URL | Relative `/api`. Vite proxies `/api` and `/health` to `VITE_PROXY_TARGET` (default `http://127.0.0.1:8000`). **The browser never needs the backend's public URL**, so nothing has to be hard-coded for Codespaces |
| Vite server | `host: 'localhost'`, `port: 5173`, `strictPort: true` (Google sign-in origin). Vite refuses unknown `Host` headers, so a forwarded `*.app.github.dev` host is blocked until allowed |

## 4. Infrastructure

| Item | Finding |
|---|---|
| `scripts/dev.sh` | Already starts Django and Vite, builds a virtualenv from the lock file, applies migrations, health-checks both. Written for macOS but portable (needs `lsof`, `shasum`, `curl`). **Reused as the Codespaces launcher** |
| `docker-compose.dev.yml` | Looks stale on `master` (read, **not executed**): the backend uses the `builder` image stage, which has the dependencies but neither the code nor a `WORKDIR`; it passes `DATABASE_URL`, which development settings ignore; it mounts `./init-scripts`, which does not exist; it publishes 5432 and 6379. Not reused |
| `docker-compose.prod.yml`, `nginx*`, `Dockerfile.frontend` | Production deployment. Not relevant to Codespaces and not reviewed in depth |
| `backend/Dockerfile` | Multi-stage production image (gunicorn, non-root). Not suitable as a workspace image |
| Persistent data | No development volume is defined on `master` other than the stale compose file's |
| Redis / PostgreSQL | CI uses `postgres:16-alpine` and `redis:7-alpine`; the new dev container uses the same images |

## 5. Mobile

| Item | Finding |
|---|---|
| Project | `hospital-automate-mobile/` (Flutter, package `hms_mobile`), Dart SDK `^3.13.7` |
| Flutter version | `3.47.9`, pinned in `.github/workflows/mobile.yml` |
| Android | CI already analyzes, tests and builds a debug APK on `ubuntu-latest` with JDK 21, so the same is feasible in a Linux Codespace |
| iOS / iPadOS | Needs macOS and Xcode (CI builds it on a macOS runner). **Impossible in a Linux Codespace**; the `ios/` project is untouched |
| Emulator | None: Codespaces has no KVM/nested virtualization |

## 6. CI/CD

`ci.yml` (Ruff, ESLint, Vitest, production build, backend tests on PostgreSQL 16 and Redis 7)
and `mobile.yml` were read. `deploy.yml`, `release.yml`, `monitor.yml` and
`mobile-integration.yml` were listed but not reviewed. No workflow was changed.

## 7. Reuse, gaps, risks

**Reused:** `scripts/dev.sh` (venv, migrations, start/stop/health), the CI images and versions
(Python 3.12, Node 24, PostgreSQL 16, Redis 7), the lock file, the Celery queue list, the
Flutter version pin, the existing Vite proxy design, `seed_demo`.

**Missing for Codespaces (now added):** a dev container; PostgreSQL and Redis services;
an opt-in PostgreSQL setting for development; trust of the forwarded Codespaces origin;
Vite allowed hosts; Celery start/stop helpers; backup/restore; a connectivity check; an
opt-in Flutter/Android installer; documentation.

**Compatibility problems found:**

1. Development settings ignore `DATABASE_URL`. Honoring it would break local setups: a
   `.env` copied from `.env.example` already defines `DATABASE_URL` for a Postgres that is
   not running, so development would stop working. The fix uses a separate opt-in
   `DEV_DATABASE_URL`.
2. `.env.example` also sets placeholder `EMAIL_HOST_USER`/`EMAIL_HOST_PASSWORD`, which makes
   development choose real SMTP with fake credentials. The Codespaces setup therefore
   writes a minimal `.env` instead of copying the example.
3. Vite's host check and Django's CSRF origin check both reject the forwarded Codespaces URL.
4. Google sign-in only accepts origins registered with the OAuth client; a Codespace URL
   changes with every codespace, so it cannot work without extra Google configuration.

**Risks:** forwarded ports made public would expose a development server holding
`DEBUG=True`; a deleted or expired Codespace deletes its database volume; storage is billed
while a Codespace is stopped; the Codespaces token may be refused when pushing changes to
`.github/workflows/`; first creation takes several minutes (image build, `npm ci`, `pip install`).

## 8. Required changes (all implemented)

See the "New files" and "Modified files" tables in the implementation report.
