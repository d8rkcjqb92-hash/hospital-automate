#!/usr/bin/env bash
# Report whether each part of the Codespaces stack works. Exit 1 if any FAIL.
# SKIP means "not started or not installed", never "passed".
#   scripts/codespaces/verify.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/scripts/codespaces/lib.sh"
failures=0

result() { # PASS|FAIL|SKIP name detail
  case "$1" in
    PASS) printf '\033[32mPASS\033[0m  %-28s %s\n' "$2" "${3:-}" ;;
    SKIP) printf '\033[33mSKIP\033[0m  %-28s %s\n' "$2" "${3:-}" ;;
    *) printf '\033[31mFAIL\033[0m  %-28s %s\n' "$2" "${3:-}"; failures=$((failures + 1)) ;;
  esac
}
check() { # name command...   (PASS when the command succeeds)
  local name=$1
  shift
  if out=$("$@" 2>&1); then result PASS "$name" "$(echo "$out" | head -n 1)"; else result FAIL "$name" "$(echo "$out" | head -n 1)"; fi
}

check "python 3.12" python3 -c 'import sys; assert sys.version_info[:2]==(3,12), sys.version; print(sys.version.split()[0])'
check "node >= 22.22" node -e 'const [a,b]=process.versions.node.split(".").map(Number); if(a<22||(a===22&&b<22)) process.exit(1); console.log(process.version)'
check "postgresql reachable" pg_isready
check "postgresql query" psql -tAc 'select 1'
check "redis reachable" redis-cli -u "${REDIS_URL:-redis://redis:6379/0}" ping

if [ -x "$VENV/bin/python" ]; then
  check "django system check" bash -c "cd '$ROOT/backend' && '$VENV/bin/python' manage.py check"
  pending=$(cd "$ROOT/backend" && "$VENV/bin/python" manage.py showmigrations --plan 2>/dev/null | grep -c '^\[ \]' || true)
  if [ "${pending:-0}" -eq 0 ]; then result PASS "migrations applied" "none pending"; else result FAIL "migrations applied" "$pending pending (run: bash scripts/dev.sh setup)"; fi
else
  result SKIP "django checks" "no virtualenv yet (bash scripts/dev.sh setup)"
fi

if curl -sf --max-time 3 -o /dev/null http://127.0.0.1:8000/health/ready/; then
  result PASS "backend /health/ready/" "http://127.0.0.1:8000"
else
  result SKIP "backend /health/ready/" "not running (npm run dev:all)"
fi
if curl -sf --max-time 3 -o /dev/null http://127.0.0.1:5173/; then
  if curl -sf --max-time 5 -o /dev/null http://127.0.0.1:5173/health/; then
    result PASS "vite -> django proxy" "5173 reaches 8000"
  else
    result FAIL "vite -> django proxy" "Vite is up but /health/ got no answer from Django"
  fi
else
  result SKIP "vite dev server" "not running (npm run dev:all)"
fi

if [ -f "$RUN_DIR/celery-worker.pid" ] && kill -0 "$(cat "$RUN_DIR/celery-worker.pid")" 2>/dev/null; then
  check "celery worker ping" bash -c "cd '$ROOT/backend' && '$VENV/bin/celery' -A config inspect ping --timeout 5 | head -n 3"
else
  result SKIP "celery worker" "not running (scripts/codespaces/celery.sh start)"
fi

if command -v flutter >/dev/null 2>&1; then
  check "flutter" flutter --version --machine
else
  result SKIP "flutter" "not installed (scripts/codespaces/install-flutter.sh)"
fi

echo
if [ "$failures" -eq 0 ]; then ok "No failures (SKIP lines were not exercised)."; else warn "$failures check(s) failed."; fi
[ "$failures" -eq 0 ]
