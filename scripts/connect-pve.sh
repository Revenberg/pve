#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/connect-pve.sh [user] [host] [remote_command]
# Environment overrides:
#   PVE_USER, PVE_HOST, PASSWORD_FILE, REMOTE_CMD

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_PASSWORD_FILE="$HOME/Documents/GitHub/ansible.password"
PASSWORD_FILE="${PASSWORD_FILE:-$DEFAULT_PASSWORD_FILE}"
PVE_USER="${PVE_USER:-${1:-ansible}}"
PVE_HOST="${PVE_HOST:-${2:-192.168.0.100}}"

if [[ -n "${REMOTE_CMD:-}" ]]; then
  REMOTE_CMD="$REMOTE_CMD"
elif [[ $# -ge 3 ]]; then
  REMOTE_CMD="${*:3}"
else
  REMOTE_CMD=""
fi

if ! command -v ssh >/dev/null 2>&1; then
  echo "Error: ssh is not installed or not in PATH."
  exit 1
fi

SSH_OPTS=(-o StrictHostKeyChecking=accept-new)
WIN_USER="${USERNAME:-${USER:-}}"
SSHPASS_BIN=""

if command -v sshpass >/dev/null 2>&1; then
  SSHPASS_BIN="sshpass"
else
  if [[ -n "$WIN_USER" && -x "/c/Users/$WIN_USER/AppData/Local/Microsoft/WinGet/Links/sshpass.exe" ]]; then
    SSHPASS_BIN="/c/Users/$WIN_USER/AppData/Local/Microsoft/WinGet/Links/sshpass.exe"
  else
    MATCHED_SSHPASS=""
    if [[ -n "$WIN_USER" ]]; then
      MATCHED_SSHPASS="$(compgen -G "/c/Users/$WIN_USER/AppData/Local/Microsoft/WinGet/Packages/xhcoding.sshpass-win32*/sshpass.exe" | head -n 1 || true)"
    fi
    if [[ -n "$MATCHED_SSHPASS" ]]; then
      SSHPASS_BIN="$MATCHED_SSHPASS"
    fi
  fi
fi

PASSWORD=""
USE_SSHPASS=0
if [[ -n "$SSHPASS_BIN" && -f "$PASSWORD_FILE" ]]; then
  PASSWORD="$(<"$PASSWORD_FILE")"
  PASSWORD="${PASSWORD%$'\r'}"
  PASSWORD="${PASSWORD%$'\n'}"
  if [[ -n "$PASSWORD" ]]; then
    USE_SSHPASS=1
  fi
fi

run_ssh() {
  if ssh -o BatchMode=yes "${SSH_OPTS[@]}" "$@" 2>/dev/null; then
    return 0
  fi

  if [[ "$USE_SSHPASS" -eq 1 ]]; then
    "$SSHPASS_BIN" -p "$PASSWORD" ssh "${SSH_OPTS[@]}" "$@"
  else
    ssh "${SSH_OPTS[@]}" "$@"
  fi
}

if [[ -n "$REMOTE_CMD" ]]; then
  echo "Running remote command on $PVE_USER@$PVE_HOST: $REMOTE_CMD"
  run_ssh "$PVE_USER@$PVE_HOST" "$REMOTE_CMD"
  exit $?
fi

echo "Connecting interactively to $PVE_USER@$PVE_HOST ..."
run_ssh -tt "$PVE_USER@$PVE_HOST"
