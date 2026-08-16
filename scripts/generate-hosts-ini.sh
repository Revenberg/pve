#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INVENTORY_FILE="${1:-$REPO_ROOT/ansible/inventories/hosts.ini}"
DEFAULT_USER="${ANSIBLE_USER:-ansible}"

MAP_OUTPUT="$($SCRIPT_DIR/vm-ip-map.sh)"
mkdir -p "$(dirname "$INVENTORY_FILE")"

{
  echo "[all]"
  echo "$MAP_OUTPUT" | awk -v user="$DEFAULT_USER" 'NR>1 && $4!="no-ip" { printf "%s ansible_host=%s ansible_user=%s\n", $2, $4, user }'
  echo
  echo "[all:vars]"
  echo "ansible_python_interpreter=/usr/bin/python3"
} > "$INVENTORY_FILE"

echo "Generated inventory: $INVENTORY_FILE"
cat "$INVENTORY_FILE"
