#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

if [[ "$SENDER" == "mouse.exited.global" ]]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

VOLUME="${INFO}"
if [[ -z "$VOLUME" ]]; then
  VOLUME="$(osascript -e 'output volume of (get volume settings)' 2>/dev/null || echo 0)"
fi
MUTED_STATE="$(osascript -e 'output muted of (get volume settings)' 2>/dev/null || echo false)"

if [[ "$MUTED_STATE" == "true" || "$VOLUME" == "0" ]]; then
  ICON="$ICON_VOLUME_MUTE"
  ICON_CLR="$RED"
  LABEL="mute"
elif (( VOLUME >= 60 )); then
  ICON="$ICON_VOLUME_HIGH"
  ICON_CLR="$FG"
  LABEL="${VOLUME}%"
elif (( VOLUME >= 25 )); then
  ICON="$ICON_VOLUME_MED"
  ICON_CLR="$FG"
  LABEL="${VOLUME}%"
else
  ICON="$ICON_VOLUME_LOW"
  ICON_CLR="$FG"
  LABEL="${VOLUME}%"
fi

sketchybar --set "$NAME" \
  icon="$ICON" \
  icon.color="$ICON_CLR" \
  label="$LABEL" \
  label.color="$FG" \
  --set volume.slider slider.percentage="$VOLUME"

if [[ "$SENDER" == "mouse.clicked" ]]; then
  # Right click quickly toggles mute
  if [[ "$BUTTON" == "right" ]]; then
    if [[ "$MUTED_STATE" == "true" ]]; then
      osascript -e 'set volume output muted false' >/dev/null 2>&1
    else
      osascript -e 'set volume output muted true' >/dev/null 2>&1
    fi
    exit 0
  fi

  CURRENT="$(sketchybar --query "$NAME" | jq -r '.popup.drawing' 2>/dev/null)"
  if [[ "$CURRENT" == "on" ]]; then
    sketchybar --set "$NAME" popup.drawing=off
    exit 0
  fi

  # Rebuild audio output switcher list via switchaudio-osx
  sketchybar --remove '/volume\.out\..*/' >/dev/null 2>&1
  CURRENT_OUT="$(SwitchAudioSource -c -t output 2>/dev/null)"
  IDX=0
  while IFS= read -r dev; do
    [[ -z "$dev" ]] && continue
    if [[ "$dev" == "$CURRENT_OUT" ]]; then
      DEV_ICON="●"
      DEV_CLR="$GREEN"
    else
      DEV_ICON="○"
      DEV_CLR="$MUTED"
    fi
    ESCAPED_DEV="$(printf '%s' "$dev" | sed "s/'/'\\\\''/g")"
    ITEM="volume.out.${IDX}"
    sketchybar --add item "$ITEM" "popup.${NAME}" \
      --set "$ITEM" \
        icon="$DEV_ICON" \
        icon.color="$DEV_CLR" \
        icon.padding_left=10 \
        icon.padding_right=6 \
        label="$dev" \
        label.color="$FG" \
        label.padding_right=10 \
        click_script="SwitchAudioSource -s '${ESCAPED_DEV}' -t output; sketchybar --set volume popup.drawing=off"
    IDX=$((IDX + 1))
  done < <(SwitchAudioSource -a -t output 2>/dev/null)

  sketchybar --set "$NAME" popup.drawing=on
fi
