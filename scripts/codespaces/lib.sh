# Shared helpers for scripts/codespaces/*.sh (sourced, not run).
info() { printf '\033[36m•\033[0m %s\n' "$*"; }
ok() { printf '\033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*" >&2; }
fail() { printf '\033[31m✗\033[0m %s\n' "$*" >&2; exit 1; }

# Same locations scripts/dev.sh uses, so both tools share one virtualenv.
DEV_HOME="${HMS_DEV_HOME:-$HOME/.local/share/hospital-automate}"
VENV="${HMS_VENV:-$DEV_HOME/venv}"
LOG_DIR="$DEV_HOME/logs"
RUN_DIR="$DEV_HOME/run"
