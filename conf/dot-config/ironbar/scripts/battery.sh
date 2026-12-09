#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cap_file=""
for f in /sys/class/power_supply/BAT*/capacity; do
  if [[ -r "$f" ]]; then
    cap_file="$f"
    break
  fi
done

if [[ -z "$cap_file" ]]; then
  printf '\n'
  exit 0
fi

cap=$(<"$cap_file")
"$SCRIPT_DIR/battery_bar.sh" "$cap"
