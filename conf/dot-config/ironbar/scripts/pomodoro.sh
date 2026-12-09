#!/bin/bash
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/r_pd.state"

if [[ ! -r "$STATE_FILE" ]]; then
  printf '\n'
  exit 0
fi

IFS=' ' read -r code passed _ < "$STATE_FILE"
if [[ -z "$code" || -z "$passed" ]]; then
  printf '\n'
  exit 0
fi

case "$code" in
  1) color="#ff8c00" ;; # working -> orange
  2) color="#4696ff" ;; # break   -> blue
  0) color="#6e6e6e" ;; # paused  -> gray
  *) color="#6e6e6e" ;;
esac

printf '<span foreground="%s">%s</span>\n' "$color" "$passed"
