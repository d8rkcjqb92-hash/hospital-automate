#!/usr/bin/env bash
# Celery worker and beat for the Codespace.
#   scripts/codespaces/celery.sh start|stop|status|logs [worker|beat]
#
# Development settings run tasks inline (CELERY_TASK_ALWAYS_EAGER=True), so a
# worker only receives work when Django itself is started with it turned off:
#   CELERY_TASK_ALWAYS_EAGER=False npm run dev:restart
# Queues match docker-compose.prod.yml (config/test_celery_routes.py).
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/scripts/codespaces/lib.sh"
BACKEND_DIR="$ROOT/backend"
QUEUES="default,notifications,reports,ai_processing,audit,maintenance"
mkdir -p "$LOG_DIR" "$RUN_DIR"

alive() { [ -n "${1:-}" ] && kill -0 "$1" 2>/dev/null; }
pid_of() { cat "$RUN_DIR/celery-$1.pid" 2>/dev/null || true; }

start_one() { # name, celery arguments...
  local name=$1 pid
  shift
  pid=$(pid_of "$name")
  if alive "$pid"; then
    ok "Celery $name already running (pid $pid)"
    return 0
  fi
  [ -x "$VENV/bin/celery" ] || fail "No virtualenv at $VENV. Run: bash scripts/dev.sh setup"
  (cd "$BACKEND_DIR" && exec nohup "$VENV/bin/celery" -A config "$@") >"$LOG_DIR/celery-$name.log" 2>&1 &
  pid=$!
  echo "$pid" >"$RUN_DIR/celery-$name.pid"
  sleep 3
  alive "$pid" || {
    tail -n 25 "$LOG_DIR/celery-$name.log" >&2
    rm -f "$RUN_DIR/celery-$name.pid"
    fail "Celery $name exited during startup (log: $LOG_DIR/celery-$name.log)"
  }
  ok "Celery $name started (pid $pid, log $LOG_DIR/celery-$name.log)"
}

stop_one() {
  local name=$1 pid
  pid=$(pid_of "$name")
  if alive "$pid" && ps -o command= -p "$pid" | grep -q "celery"; then
    kill -TERM "$pid" && ok "Stopped Celery $name (pid $pid)"
  else
    info "Celery $name is not running"
  fi
  rm -f "$RUN_DIR/celery-$name.pid"
}

case "${1:-status}" in
  start)
    start_one worker worker --loglevel=info --concurrency=2 -Q "$QUEUES"
    start_one beat beat --loglevel=info --scheduler django_celery_beat.schedulers:DatabaseScheduler
    info "Tasks reach this worker only if Django runs with CELERY_TASK_ALWAYS_EAGER=False."
    ;;
  stop)
    stop_one beat
    stop_one worker
    ;;
  status)
    for name in worker beat; do
      pid=$(pid_of "$name")
      if alive "$pid"; then ok "Celery $name running (pid $pid)"; else warn "Celery $name not running"; fi
    done
    ;;
  logs) tail -n 40 -f "$LOG_DIR/celery-${2:-worker}.log" ;;
  *) fail "Unknown command '$1' (use start, stop, status or logs)" ;;
esac
