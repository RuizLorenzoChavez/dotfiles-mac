#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

if [[ "$SENDER" == "mouse.clicked" ]]; then
  open -a Calendar >/dev/null 2>&1
  exit 0
fi

sketchybar --set "$NAME" label="$(date '+%a, %d %b %Y %H:%M:%S')"
