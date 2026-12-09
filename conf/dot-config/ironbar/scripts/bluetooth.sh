#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

pct=""

# 1. Try UPower first (most reliable on modern BlueZ + UPower setups)
if command -v upower >/dev/null 2>&1; then
  while IFS= read -r dev; do
    info=$(upower -i "$dev" 2>/dev/null)
    if grep -qiE '^\s*(headset|headphones|audio)' <<< "$info" || [[ "$dev" == *headset* ]]; then
      pct=$(awk -F: '/percentage:/ { gsub(/[^0-9]/, "", $2); print $2; exit }' <<< "$info")
      [[ -n "$pct" ]] && break
    fi
  done < <(upower -e 2>/dev/null)
fi

# 2. Fallback to bluetoothctl info for connected audio devices
if [[ -z "$pct" ]] && command -v bluetoothctl >/dev/null 2>&1; then
  while IFS= read -r mac; do
    info=$(bluetoothctl info "$mac" 2>/dev/null)
    if grep -q "Connected: yes" <<< "$info" && grep -qiE "Icon: audio-(headset|headphones|card)" <<< "$info"; then
      pct=$(sed -nE 's/.*Battery Percentage:.*\(([0-9]+)\).*/\1/p' <<< "$info" | head -n1)
      if [[ -n "$pct" ]]; then
        break
      else
        # Connected audio device without battery reporting
        printf '<span foreground="#ffffff">BLTH</span>\n'
        exit 0
      fi
    fi
  done < <(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}')
fi

if [[ -z "$pct" ]]; then
  printf '\n'
  exit 0
fi

bar=$("$SCRIPT_DIR/battery_bar.sh" "$pct")
printf '<span foreground="#ffffff">BLTH: </span>%s\n' "$bar"
