#!/usr/bin/env bash
# Restore a dump made by db-backup.sh into the development database.
#   scripts/codespaces/db-restore.sh <file.dump> --yes
# This REPLACES the current contents of the database. Without --yes it only
# shows what it would do.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/scripts/codespaces/lib.sh"

file="${1:-}"
[ -n "$file" ] && [ -f "$file" ] || fail "Usage: db-restore.sh <file.dump> --yes"
pg_isready -q || fail "PostgreSQL is not reachable (PGHOST=${PGHOST:-unset})"

if [ "${2:-}" != "--yes" ]; then
  warn "Would replace the contents of database '${PGDATABASE:-hms_dev}' with $file."
  warn "Take a backup first (db-backup.sh), stop Django and Celery, then add --yes to proceed."
  exit 2
fi

pg_restore --clean --if-exists --no-owner --dbname "${PGDATABASE:-hms_dev}" "$file"
ok "Restored $file into ${PGDATABASE:-hms_dev}. Run: bash scripts/dev.sh setup (applies any newer migrations)"
