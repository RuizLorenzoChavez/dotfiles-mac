#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map.sh"

SID="$1"

if [[ -z "$FOCUSED_WORKSPACE" ]]; then
  FOCUSED_WORKSPACE="$(aerospace list-workspaces --focused 2>/dev/null)"
fi

if [[ "$SENDER" == "mouse.clicked" ]]; then
  aerospace workspace "$SID" >/dev/null 2>&1
  exit 0
fi

# Collect unique app icons for windows in this workspace
icon_strip=""
while IFS= read -r app; do
  [[ -z "$app" ]] && continue
  __icon_map "$app"
  icon_strip+="${icon_result}"
done < <(aerospace list-windows --workspace "$SID" --format '%{app-name}' 2>/dev/null | awk '!seen[$0]++')

if [[ "$SID" == "$FOCUSED_WORKSPACE" ]]; then
  # Active workspace: monochrome #CCCCCC pill matching JankyBorders
  args=(
    --set "$NAME"
    background.drawing=on
    background.color="$SPACE_ACTIVE_BG"
    background.corner_radius=8
    background.height=22
    icon="$SID"
    icon.color="$SPACE_ACTIVE_FG"
  )
  if [[ -n "$icon_strip" ]]; then
    args+=(
      label="$icon_strip"
      label.drawing=on
      label.color="$SPACE_ACTIVE_FG"
      label.padding_right=7
      icon.padding_left=7
      icon.padding_right=3
    )
  else
    args+=(
      label=""
      label.drawing=off
      icon.padding_left=8
      icon.padding_right=8
    )
  fi
elif [[ -n "$icon_strip" ]]; then
  # Occupied inactive workspace
  args=(
    --set "$NAME"
    background.drawing=on
    background.color="$SPACE_OCCUPIED_BG"
    background.corner_radius=8
    background.height=22
    icon="$SID"
    icon.color="$SPACE_OCCUPIED_FG"
    label="$icon_strip"
    label.drawing=on
    label.color="$FG"
    label.padding_right=7
    icon.padding_left=7
    icon.padding_right=3
  )
else
  # Empty inactive workspace
  args=(
    --set "$NAME"
    background.drawing=off
    icon="$SID"
    icon.color="$SPACE_EMPTY_FG"
    label=""
    label.drawing=off
    icon.padding_left=7
    icon.padding_right=7
  )
fi

sketchybar "${args[@]}"
