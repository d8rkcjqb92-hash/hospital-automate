# GitHub Codespaces setup guide

Develop Hospital Automate entirely in the browser. Your Mac only needs Chrome.
Status of what has been verified: see
[GITHUB_CODESPACES_IMPLEMENTATION_REPORT.md](GITHUB_CODESPACES_IMPLEMENTATION_REPORT.md).

## 1. Open the repository

Go to <https://github.com/krsantosh4453-pixel/hospital-automate> and sign in.

## 2. Create a Codespace

1. Click the green **Code** button, then the **Codespaces** tab.
2. Click **...** (top right of that panel) > **New with options...** (not the plain "+").
3. Fill in:
   - **Branch**: the branch that contains the `.devcontainer/` folder (see section 3).
   - **Dev container configuration**: Hospital Automate (the only one).
   - **Region**: the nearest one offered.
   - **Machine type**: **2-core** to start (see section 4).
4. Click **Create codespace**.

## 3. Choose the branch

`.devcontainer/` must exist on the branch you pick, otherwise GitHub builds a generic
container. Commit it to a branch and push first (do this from your Mac only once, or ask
Claude to commit it for you). Code you have not committed and pushed will not be in the
Codespace.

## 4. Choose the machine

| Machine | Use it for | Notes |
|---|---|---|
| **2-core / 8 GB** (start here) | Editing, Django + Vite + PostgreSQL + Redis + Celery, frontend tests, backend tests | Estimated memory use about 3 GB (not measured) |
| **4-core / 16 GB** | Flutter/Android builds (Gradle), full backend suite on PostgreSQL, Playwright | Costs twice as much per hour. Switch only when needed: github.com/codespaces > **...** > **Change machine type** |

## 5. Open browser VS Code

Creating the Codespace opens VS Code in the browser tab automatically. The first creation
builds the image and runs setup (about 5-10 minutes; view progress with
**F1 > Codespaces: View Creation Log**). Later resumes take seconds.

## 6. Initialize the project

Setup runs by itself (`scripts/codespaces/post-create.sh`): it writes a minimal `.env`,
runs `npm ci`, builds the Python virtualenv from `backend/requirements-lock.txt` and
applies all migrations to PostgreSQL. To repeat it: `bash scripts/codespaces/post-create.sh`
(safe; it never overwrites `.env` or the database).

Optional demo data (synthetic hospital with one login per role):

```bash
source ~/.local/share/hospital-automate/venv/bin/activate
cd backend && python manage.py seed_demo --password 'choose-a-long-password'
```

## 7. Start Django and 8. React

```bash
npm run dev:all
```

This is the project's own launcher (`scripts/dev.sh`): Django on 8000, Vite on 5173, with a
health check of the Vite-to-Django proxy. Single parts: `npm run dev:status`,
`npm run dev:logs`, `bash scripts/dev.sh restart backend`, `npm run dev:stop`.

## 9. PostgreSQL and Redis

They start with the Codespace (dev container services, healthy before setup runs). Nothing
to start. Check them:

```bash
pg_isready && psql -c '\dt' | head      # PostgreSQL
redis-cli -u "$REDIS_URL" ping          # Redis -> PONG
```

## 10. Celery

Development runs tasks inline, so Celery is optional. To test real background tasks:

```bash
bash scripts/codespaces/celery.sh start      # worker + beat
CELERY_TASK_ALWAYS_EAGER=False npm run dev:restart   # Django sends tasks to the worker
bash scripts/codespaces/celery.sh status | logs worker | stop
```

## 11. Open the forwarded ports

Open the **PORTS** tab (bottom panel). Click the globe icon next to **5173** (Web app).
Port **8000** is the API: `/api/docs/`, `/admin/`, `/health/ready/`. PostgreSQL and Redis
are not forwarded on purpose. Keep both ports **Private** (right-click > Port Visibility).
Only you, signed in to GitHub, can open private ports.

The web app calls `/api` on its own address and Vite forwards it to Django, so no backend
URL needs configuring.

## 12. Run tests

```bash
source ~/.local/share/hospital-automate/venv/bin/activate

# Backend on PostgreSQL (like CI; TEST_DATABASE_URL is preset). Serial: --parallel fails.
cd backend && DJANGO_SETTINGS_MODULE=config.settings.testing python manage.py test --noinput
# Faster, in-memory SQLite:
cd backend && env -u TEST_DATABASE_URL DJANGO_SETTINGS_MODULE=config.settings.testing python manage.py test --noinput

# Frontend
npm run lint && npm test && npm run build

# Everything connected: PostgreSQL, Redis, Django, Vite proxy, Celery, Flutter
bash scripts/codespaces/verify.sh
```

Browser end-to-end tests are optional: `npx playwright install --with-deps chromium` first.

## Mobile (Flutter)

```bash
bash scripts/codespaces/install-flutter.sh                          # Flutter, JDK 21, Android command-line tools
bash scripts/codespaces/install-flutter.sh --accept-android-licenses  # after reading the Android SDK licences
cd hospital-automate-mobile && flutter analyze && flutter test
cd hospital-automate-mobile && flutter build apk --debug
```

| Task | In a Codespace? |
|---|---|
| `flutter analyze`, `dart format`, `flutter test` | Yes (Flutter installed on demand) |
| Android APK/AAB build | Yes, after accepting the Android SDK licences; use a 4-core machine |
| Install on a phone/emulator | No: download the APK from the Explorer and install it elsewhere |
| Android emulator | **No** (no virtualization) |
| iOS/iPadOS simulator, iOS build, signing | **No.** Needs macOS and Xcode (e.g. the macOS runner in `mobile.yml`). The `ios/` project is untouched |

## 13. Commit and push

Use the **Source Control** panel or the terminal:

```bash
git status
git switch -c feature/my-change        # work on a branch, not master
git add <files>                        # prefer naming files over `git add .`
git commit -m "feat: describe the change"
git push -u origin feature/my-change
```

The Codespace is already authenticated for this repository. A push that changes
`.github/workflows/*` may be refused because the Codespace token lacks the `workflow` scope.

## 14. Stop a Codespace

Compute billing stops when it stops. **F1 > Codespaces: Stop Current Codespace**, or
<https://github.com/codespaces> > **...** > **Stop codespace**. It also stops by itself
after the idle timeout (default 30 minutes; change under Settings > Codespaces).

## 15. Resume a Codespace

<https://github.com/codespaces> > click the Codespace. Files, `node_modules`, the virtualenv
and the database are all still there. **Servers do not restart by themselves**: run
`npm run dev:all` (and `celery.sh start` if you use it).

## 16. Back up and restore the development database

```bash
bash scripts/codespaces/db-backup.sh                 # writes ~/hms-db-backups/hms_dev-<time>.dump
# Download it: right-click the file in the Explorer > Download (keep it outside the Codespace)
bash scripts/codespaces/db-restore.sh ~/hms-db-backups/<file>.dump            # shows what it would do
bash scripts/codespaces/db-restore.sh ~/hms-db-backups/<file>.dump --yes      # replaces the database
```

Lifecycle: the database lives in a Docker volume of the Codespace. It survives stop and
resume, but **it is deleted with the Codespace** (manual delete, or GitHub's automatic
deletion after 30 days without use, by default). Treat it as disposable: everything needed
to rebuild it is `migrate` plus `seed_demo`. **Never put real patient data in a Codespace.**
Download a backup before deleting a Codespace whose data you want to keep, and delete the
downloaded file when you no longer need it.

## 17. Avoid unnecessary charges

- Stop the Codespace when you finish (do not just close the tab; it keeps running until idle).
- Lower the idle timeout to 15-30 minutes and the retention period (Settings > Codespaces).
- Use 2-core by default; switch to 4-core only for builds and the full test run.
- Delete Codespaces you no longer need (storage is billed even while stopped) at
  <https://github.com/codespaces>.
- Keep a spending limit of $0 or a small cap (Settings > Billing and licensing > Budgets and alerts).
- Do not enable Codespaces prebuilds for this repository (they use storage and Actions minutes).

Costs: [GITHUB_CODESPACES_COST_ESTIMATE.md](GITHUB_CODESPACES_COST_ESTIMATE.md).
Secrets: [GITHUB_CODESPACES_SECRETS.md](GITHUB_CODESPACES_SECRETS.md).

## Troubleshooting

| Symptom | Fix |
|---|---|
| "Blocked request. This host is not allowed" in the browser | Vite did not get `VITE_ALLOWED_HOSTS`: check `echo $VITE_ALLOWED_HOSTS` (should print `.app.github.dev`), then `npm run dev:restart` |
| 403 CSRF failure when signing in | Django does not trust this Codespace's origin: check `echo $CODESPACES $CODESPACE_NAME`, then `bash scripts/dev.sh restart backend` |
| Vite answers 502 on `/api` | Django is not running: `npm run dev:status`, `npm run dev:logs` |
| `pg_isready` says no response | The database service is still starting or stopped: **F1 > Codespaces: Rebuild Container** |
| Google sign-in fails | Expected; see [GITHUB_CODESPACES_SECRETS.md](GITHUB_CODESPACES_SECRETS.md). Use the `seed_demo` logins |
| Port 5173 already in use | An earlier Vite is running: `npm run dev:stop` |
