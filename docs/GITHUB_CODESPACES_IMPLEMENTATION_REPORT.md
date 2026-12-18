# GitHub Codespaces implementation report

Date: 2026-12-19. Status: **built and exercised in a running 4-core Codespace.** The full
backend suite passed (1835 tests, 0 failures, 0 errors, 0 skipped). Opening the app through
the forwarded URL in a browser, Flutter, Google sign-in and the end-to-end suites were **not**
tested (section 7). Branch `codespaces/dev-environment` is pushed to GitHub (5 commits on top
of `master` `2673bf2`); nothing was merged into `master` and no branch was deleted.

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
| `.devcontainer/devcontainer.json` | Codespaces entry: Compose service, Node 24, GitHub CLI and sshd features, ports 5173/8000, extensions, recommended secrets, 2-core minimum |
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

### 3a. Defects found by the first real run, and their fixes

| # | Symptom | Root cause | Fix (commit) |
|---|---|---|---|
| 1 | First Codespace fell into GitHub's recovery container (Alpine, none of the services) | `apt-get update` failed in the Dockerfile: the base image ships a Yarn apt source whose signing key had expired (`NO_PUBKEY 62D54FD4003F6525`) | Drop sources that point at `dl.yarnpkg.com` before updating; Yarn is unused (`b69a226`) |
| 2 | `gh codespace ssh` refused to connect to the real dev container | No SSH server in the image | Added the `sshd` dev container feature (`9a3e358`) |
| 3 | Full backend suite: 8 failures and 1 error, all in `security_tests.test_settings_loading` | My compose file set `PATIENT_OTP_DELIVERY=console` for the whole container. Those tests start a subprocess that loads the production settings, inherits the variable, and production correctly rejects `console` (`production.py` line 509). Development settings already default to `console`, so the variable was redundant | Removed it from `docker-compose.yml` and from the secrets document (`c9061da`). No test was changed, skipped or weakened |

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

Everything below ran **inside the Codespace** (4 cores, 16 GB, Debian 12 container,
PostgreSQL 16 and Redis 7 sidecars) unless it says otherwise.

### 7.1 Environment and services

| Check | Result |
|---|---|
| Dev container build | **Passed** on the second attempt (defect 1 above) |
| Python 3.12.11, Node 24.24.0, npm 11.21.3, psql and pg_dump 16.16, redis-cli 7.0.15, gh 2.108.0 | Present |
| PostgreSQL, Redis | `accepting connections`, `PONG` |
| `post-create`: `.env`, `npm ci` (306 packages), virtualenv, migrations | **Passed**; 211 migrations applied |
| Django uses PostgreSQL, not SQLite | **Confirmed**: vendor `postgresql`, database `hms_dev`, 211 rows in `django_migrations`; the test settings use `hms_test` on the same server |
| `scripts/codespaces/verify.sh` | **10 PASS, 1 SKIP (Flutter), 0 FAIL**; run on first start and again after the Codespace was stopped and restarted |
| Vite -> Django proxy, Django `/health/ready/` | **Passed** |
| Celery | Worker answered `ping`; beat running |
| Codespaces host and CORS rules with the real forwarded name | **6 of 6 as expected** (own host 200 on Vite and Django, unknown host 403 and 400, own origin allowed, other origin not). These requests set `Host` and `Origin` headers against `127.0.0.1`; they do not go through GitHub's port forwarder |
| Forwarded ports | Both `private` (read from `gh codespace ports`) |

### 7.2 Backend

Command: `DJANGO_SETTINGS_MODULE=config.settings.testing python manage.py test --noinput`
(serial; PostgreSQL through `TEST_DATABASE_URL`; Django, Vite and Celery running at the same time).

| Run | Result |
|---|---|
| First full run, before defect 3 was fixed | 1835 tests in 293.6 s: **FAILED (failures=8, errors=1)**, all in `security_tests.test_settings_loading` |
| That module alone, container variable present | 18 tests: failures=8, errors=1 |
| That module alone, variable unset | 18 tests: **OK** (this proved the cause) |
| Full run after the fix (`c9061da`), Codespace stopped and restarted first | **Ran 1835 tests in 330.829 s: OK, exit code 0.** Passed 1835, failed 0, errors 0, skipped 0 (the summary has no `skipped=` part) |
| Targeted, verbose: the 15 new helper tests and the 18 settings-loading tests | **33 of 33 OK** (15 + 18) |

The 15 new helper tests now also pass under Django's own runner, which the earlier
standard-library run could not show.

### 7.3 Frontend

Run on the Codespace built from `9a3e358` (the later `c9061da` only touched the compose file
and a document, not frontend code).

| Check | Result |
|---|---|
| `npm run lint` | **0 errors, 16 warnings** (React hook dependency warnings in existing files) |
| `npm test` (Vitest) | **64 files, 320 tests passed** |
| `npm run build` | **Passed** |

### 7.4 Not executed

- Opening the app in a browser through the forwarded `https://<name>-5173.app.github.dev` URL,
  and a sign-in over it. The ports are private and need your browser session.
- Flutter install, analyze, tests and APK build.
- Google sign-in (cannot work without registering the Codespace origin).
- Playwright end-to-end and mobile integration suites.
- shellcheck (not installed on the Mac; not run in the Codespace).
- Running the backend suite on SQLite, which is the Mac workflow and not part of this work.

## 8. Remaining limitations

- The forwarded-URL browser path is untested (7.4).
- Dev servers and Celery do not survive the Codespace stopping (30 minutes idle by default).
  Start them again with `npm run dev:all` and `bash scripts/codespaces/celery.sh start`.
- `gh codespace ssh` shells have `CODESPACES=true` but not `CODESPACE_NAME` or the forwarding
  domain, so servers started that way do not get the Codespaces origins. Start them from the
  Codespaces terminal or from `bash -l`.
- After the first rebuild, `gh codespace ssh` hung until the Codespace was stopped and started
  again. The cause was not determined (the Mac was also short of memory at that time).
- Google sign-in cannot work without per-Codespace origin registration; use demo logins.
- No iOS or emulator; Android only builds APKs.
- Six tracked `.pyc` files and the stale `docker-compose.dev.yml` remain as found.
- `deploy.yml`, `release.yml`, `monitor.yml` and `mobile-integration.yml` were not reviewed.
- Your uncommitted chatbot work and your `node_modules.nosync` Vite line are not in the
  branch; they stay in your project folder and in `~/hms-wip-backup-2026-12-18`.

## 9. GitHub account settings and billing actually used

- The repository belongs to `krsantosh4453-pixel`, whose sign-in is blocked on a lost
  two-factor device (account recovery pending). The Codespace was therefore created from the
  second account, `d8rkcjqb92-hash`, on the public repository. GitHub reports that account as
  the billing owner. The `codespace` scope was granted on that account only.
- Machine `standardLinux32gb` (4 cores, 16 GB RAM, 32 GB storage), idle timeout 30 minutes,
  retention 30 days, location Central India, both forwarded ports private.
- That account holds three Codespaces: the working one, a first attempt that fell into
  recovery mode (still present), and an unrelated `github/codespaces-django` template.
  Nothing was deleted.
- That account's plan, payment method and spending limit were not inspected, so whether the
  free quota applies without charge is not confirmed.
- No repository permission changes were made or are needed.

## 10. Required Codespaces secrets

None required. Optional: see [GITHUB_CODESPACES_SECRETS.md](GITHUB_CODESPACES_SECRETS.md).

## 11. Browser setup

See [GITHUB_CODESPACES_SETUP_GUIDE.md](GITHUB_CODESPACES_SETUP_GUIDE.md).

## 12. Estimated monthly cost

Rates read on 2026-12-18 and not yet re-verified: 4-core $0.36 per hour, 2-core $0.18 per
hour, storage $0.07 per GB-month while the Codespace exists, free quota 120 core-hours and
15 GB-month (Free plan). On 4 cores the free quota is about 30 hours a month. Estimates:
2-core 10 h/week $0, 2-core 20 h/week about $4.86, 4-core 20 h/week about $20.52.
Actual usage so far was not read from GitHub's billing page.
See [GITHUB_CODESPACES_COST_ESTIMATE.md](GITHUB_CODESPACES_COST_ESTIMATE.md).

## 13. Security considerations

Ports stay private; PostgreSQL and Redis are not published or forwarded; no secrets in Git;
the dev database password is a throwaway for synthetic data only; trusted origins are exact
and validated; restore requires `--yes`; Android licences need an explicit flag; no real
patient data may enter a Codespace. Multi-hospital isolation, authentication and permissions
code was not touched.

## 14. Rollback

Branch `codespaces/dev-environment` exists on GitHub and is not merged; `master` is untouched.
To abandon the work: leave the branch alone or delete it (your decision), and delete the
Codespaces you no longer want in the GitHub UI or with `gh codespace delete`.

To remove the changes from a working copy instead: remove `.devcontainer/`,
`scripts/codespaces/`, `backend/config/settings/codespaces.py`,
`backend/config/test_codespaces_settings.py` and the five `docs/GITHUB_CODESPACES_*.md` files.
In `development.py` take out the `from .codespaces import (...)` block, the
`_postgres_database` block and the `_codespaces_origins`/`ALLOWED_HOSTS` block. In
`vite.config.js` take out `EXTRA_ALLOWED_HOSTS` and restore `host: 'localhost'`; do not revert
the whole file in your project folder, because it holds your uncommitted `node_modules.nosync`
change. In `docs/README.md` take out the Codespaces line.
