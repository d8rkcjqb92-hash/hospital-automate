#!/usr/bin/env bash
# Dump the development PostgreSQL database to a compressed file.
#   scripts/codespaces/db-backup.sh [target-directory]
# The default target is ~/hms-db-backups (outside the repository, so it can
# never be committed). Download the file from the VS Code Explorer
# (right-click > Download) to keep it beyond this Codespace.
# The data is synthetic development data. Never put real patient data here.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/scripts/codespaces/lib.sh"

target_dir="${1:-$HOME/hms-db-backups}"
mkdir -p "$target_dir"
chmod 700 "$target_dir"
file="$target_dir/${PGDATABASE:-hms_dev}-$(date +%Y%m%d-%H%M%S).dump"

pg_isready -q || fail "PostgreSQL is not reachable (PGHOST=${PGHOST:-unset})"
pg_dump --format=custom --no-owner --file "$file"
chmod 600 "$file"
ok "Backup written: $file ($(du -h "$file" | cut -f1))"
