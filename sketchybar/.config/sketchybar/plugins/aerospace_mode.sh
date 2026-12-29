#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

MODE="${MODE:-main}"

if [[ -z "$MODE" || "$MODE" == "main" ]]; then
  sketchybar --set "$NAME" drawing=off
else
  sketchybar --set "$NAME" \
    drawing=on \
    icon="$ICON_MODE" \
    icon.color="$BG" \
    label="$MODE" \
    label.color="$BG" \
    background.drawing=on \
    background.color="$YELLOW" \
    background.corner_radius=8 \
    background.height=22
fi
