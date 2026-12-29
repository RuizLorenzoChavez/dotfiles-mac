#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

# Handle clicks: left = play/pause, right = next track
if [[ "$SENDER" == "mouse.clicked" ]]; then
  if [[ "$BUTTON" == "right" ]]; then
    media-control next-track >/dev/null 2>&1
  else
    media-control toggle-play-pause >/dev/null 2>&1
  fi
  sleep 0.35
fi

# Query active media (works with Firefox, Safari, Chrome, Music, Spotify on macOS 26)
DATA="$(media-control get 2>/dev/null)"

if [[ -z "$DATA" || "$DATA" == "null" ]]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

PLAYING="$(echo "$DATA" | jq -r '.playing // false' 2>/dev/null)"
TITLE="$(echo "$DATA" | jq -r '.title // ""' 2>/dev/null)"
ARTIST="$(echo "$DATA" | jq -r '.artist // ""' 2>/dev/null)"

if [[ -z "$TITLE" || "$TITLE" == "null" ]]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

LABEL="$TITLE"
if [[ -n "$ARTIST" && "$ARTIST" != "null" && ${#TITLE} -lt 12 ]]; then
  LABEL="${TITLE} · ${ARTIST}"
fi

if [[ "$PLAYING" == "true" ]]; then
  ICON="$ICON_MEDIA_PLAY"
  ICON_CLR="$CYAN"
  LABEL_CLR="$FG"
else
  ICON="$ICON_MEDIA_PAUSE"
  ICON_CLR="$MUTED"
  LABEL_CLR="$MUTED"
fi

sketchybar --set "$NAME" \
  drawing=on \
  icon="$ICON" \
  icon.color="$ICON_CLR" \
  label="$LABEL" \
  label.color="$LABEL_CLR"
