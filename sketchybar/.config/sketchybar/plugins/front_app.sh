#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/plugins/icon_map.sh"

APP="$INFO"
if [[ -z "$APP" ]]; then
  APP="$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null | head -n 1)"
fi
if [[ -z "$APP" ]]; then
  APP="$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true' 2>/dev/null)"
fi

if [[ -n "$APP" ]]; then
  __icon_map "$APP"
  sketchybar --set "$NAME" \
    drawing=on \
    icon="$icon_result" \
    label="$APP"
else
  sketchybar --set "$NAME" drawing=off
fi
