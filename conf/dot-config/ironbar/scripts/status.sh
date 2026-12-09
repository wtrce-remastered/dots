#!/bin/bash
WHITE="#ffffff"
GRAY="#6e6e6e"
ORANGE="#ff8c00"

# PipeWire Sink
sink_out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
if [[ -n "$sink_out" && "$sink_out" != *"[MUTED]"* ]]; then
  c_sin="$WHITE"
else
  c_sin="$GRAY"
fi

# PipeWire Mic
mic_out=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)
if [[ -n "$mic_out" && "$mic_out" != *"[MUTED]"* ]]; then
  c_mic="$WHITE"
else
  c_mic="$GRAY"
fi

# NetworkManager + amn0 VPN interface
c_net="$GRAY"
if ip -o link show dev amn0 2>/dev/null | grep -qE '<[^>]*\bUP\b[^>]*>'; then
  c_net="$ORANGE"
else
  nm_state=$(nmcli -t -f STATE general 2>/dev/null)
  if [[ "$nm_state" == connected* ]]; then
    c_net="$WHITE"
  fi
fi

printf '<span foreground="%s">SIN</span><span foreground="%s">/</span><span foreground="%s">MIC</span><span foreground="%s">/</span><span foreground="%s">NET</span>\n' \
  "$c_sin" "$GRAY" "$c_mic" "$GRAY" "$c_net"
