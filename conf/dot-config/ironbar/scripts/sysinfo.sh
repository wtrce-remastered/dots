#!/bin/bash
PREV_FILE="${XDG_RUNTIME_DIR:-/tmp}/ironbar_cpu.prev"

read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
total=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle_all=$((idle + iowait))

cpu_pct=0
if [[ -r "$PREV_FILE" ]]; then
  read -r prev_total prev_idle < "$PREV_FILE"
  diff_total=$((total - prev_total))
  diff_idle=$((idle_all - prev_idle))
  if (( diff_total > 0 )); then
    cpu_pct=$(( (100 * (diff_total - diff_idle)) / diff_total ))
  fi
fi
printf '%s %s\n' "$total" "$idle_all" > "$PREV_FILE"

mem_used_gb=$(awk '
  /^MemTotal:/     { total = $2 }
  /^MemAvailable:/ { avail = $2 }
  END {
    used_gb = (total - avail) / 1048576
    printf "%.1fG", used_gb
  }
' /proc/meminfo)

printf '<span foreground="#969696">CPU </span><span foreground="#ffffff">%d%%</span><span foreground="#6e6e6e">  </span><span foreground="#969696">RAM </span><span foreground="#ffffff">%s</span>\n' "$cpu_pct" "$mem_used_gb"
