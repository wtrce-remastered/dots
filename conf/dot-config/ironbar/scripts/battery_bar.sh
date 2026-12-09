#!/bin/bash
# Renders battery percentage as colored Pango markup (e.g. "80%").
# Usage: battery_bar.sh <percentage 0-100>

pct="${1:-0}"
if ! [[ "$pct" =~ ^[0-9]+$ ]]; then
  pct=0
fi
(( pct > 100 )) && pct=100
(( pct < 0 )) && pct=0

if (( pct > 50 )); then
  color="#50c878"   # C_GREEN
elif (( pct > 25 )); then
  color="#ff8c00"   # C_ORANGE
else
  color="#eb5555"   # C_RED
fi

printf '<span foreground="%s">%d%%</span>\n' "$color" "$pct"
