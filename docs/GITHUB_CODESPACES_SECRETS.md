# Codespaces secrets and environment variables

Nothing secret is committed. Real values go into **GitHub Codespaces secrets**
(github.com > Settings > Codespaces > Secrets, or the repository's Settings > Secrets and
variables > Codespaces). A secret reaches every terminal and process in the Codespace as an
ordinary environment variable, and environment variables win over `.env`.

**All secrets are optional.** With none set, a Codespace still starts: it generates its own
Django secret key, prints OTP codes and e-mails to the Django log, and uses mock AI providers.

## Secrets worth setting

| Secret | Needed for | Without it |
|---|---|---|
| `DJANGO_SECRET_KEY` | A stable key across Codespaces | `scripts/codespaces/post-create.sh` generates a random key into the git-ignored `.env` |
| `GOOGLE_CLIENT_ID` | Google sign-in | A placeholder is used; Google sign-in fails (see below). Use the seeded demo logins instead |
| `AI_SCRIBE_API_KEY` | Real LLM answers in the AI scribe | `AI_SCRIBE_ALLOW_MOCK_PROVIDERS` (default on in development) returns canned output |
| `EMAIL_HOST_USER`, `EMAIL_HOST_PASSWORD` | Real SMTP e-mail (Gmail needs an app password). **Set both or neither** | OTP e-mails print to the Django log |
| `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN` | Real SMS OTP, only together with `PATIENT_OTP_DELIVERY=sms` | Codes print to the Django log (`PATIENT_OTP_DELIVERY=console`) |

Other providers (ABDM, WhatsApp, Firebase, chatbot cloud model) follow the names in
`.env.example`; add them as secrets only when you are working on that integration. Use
sandbox or test credentials; never production keys.

## Set by the dev container (not secrets)

| Variable | Value | Purpose |
|---|---|---|
| `DEV_DATABASE_URL` | `postgres://hms_dev:...@postgres:5432/hms_dev` | Opt-in PostgreSQL for development settings |
| `TEST_DATABASE_URL` | same server, database `hms_test` | Backend tests on PostgreSQL, as CI |
| `REDIS_URL`, `CELERY_BROKER_URL`, `CELERY_RESULT_BACKEND` | `redis://redis:6379/0` | Celery broker/results |
| `VITE_DEV_HOST`, `VITE_ALLOWED_HOSTS` | `127.0.0.1`, `.app.github.dev` | Vite binding and accepted host names |
| `PATIENT_OTP_DELIVERY` | not set (development settings default to `console`) | Patient OTP printed to the log. Deliberately not set container-wide: the production-settings tests inherit the container environment and reject `console` |
| `PGHOST`, `PGUSER`, `PGPASSWORD`, `PGDATABASE` | the database above | `psql`, `pg_dump`, `pg_restore` |

The database password in `.devcontainer/docker-compose.yml` protects a throwaway database
that only the workspace container can reach (no port is published) and that holds synthetic
data. It is not a secret and must never be reused for anything real.

## Google sign-in in a Codespace

Google accepts only origins registered for the OAuth client, and each Codespace has its own
URL (`https://<codespace-name>-5173.app.github.dev`). Options: use the demo logins created
by `seed_demo` (recommended), or add the current Codespace URL to the Google client's
authorized JavaScript origins every time (not recommended for the production client; use a
separate development client).

## Rules

- Never paste credentials into `.env.example`, the dev container files or a commit.
- Never put real patient data in a Codespace. Use `seed_demo` data only.
- Keep forwarded ports **Private** (the default). A public port exposes a `DEBUG=True` server.
- Rotate any key that was ever typed into a tracked file.
