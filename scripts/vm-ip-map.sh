#!/usr/bin/env bash
set -euo pipefail

# Optional subnet sweep, defaults to /22 blocks 192.168.0.0 - 192.168.3.255
BASE_PREFIX="${BASE_PREFIX:-192.168}"
START_OCTET="${START_OCTET:-0}"
END_OCTET="${END_OCTET:-3}"

for i in $(seq "$START_OCTET" "$END_OCTET"); do
  for j in $(seq 1 254); do
    ping -c1 -W1 "$BASE_PREFIX.$i.$j" >/dev/null 2>&1 &
  done
done
wait

echo "VMID NAME MAC IPv4 STATE"

for vmid in $(qm list | awk '$3=="running"{print $1}'); do
  name=$(qm config "$vmid" | awk -F': ' '/^name:/{print $2}')
  mac=$(qm config "$vmid" | sed -n 's/^net[0-9]*:.*virtio=\([^,]*\).*/\1/p' | head -n1 | tr 'A-F' 'a-f')

  if [[ -z "${mac:-}" ]]; then
    echo "$vmid ${name:-unknown} no-mac no-ip unknown"
    continue
  fi

  line=$(ip -4 neigh show | awk -v m="$mac" 'tolower($5)==m {print; exit}')
  ip=$(awk '{print $1}' <<<"${line:-}")
  state=$(awk '{print $NF}' <<<"${line:-}")

  if [[ -z "${ip:-}" ]]; then
    ip="no-ip"
    state="not-in-neigh"
  fi

  echo "$vmid ${name:-unknown} $mac $ip $state"
done
