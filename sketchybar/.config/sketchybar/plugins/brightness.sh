#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

if [[ "$SENDER" == "mouse.exited.global" ]]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

# Read built-in display brightness via DisplayServices (works natively on Apple Silicon)
BRIGHTNESS="$(python3 - <<'PY'
import ctypes
try:
    ds = ctypes.CDLL("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices")
    cg = ctypes.CDLL("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics")
    cg.CGMainDisplayID.restype = ctypes.c_uint32
    did = cg.CGMainDisplayID()
    val = ctypes.c_float()
    if ds.DisplayServicesGetBrightness(did, ctypes.byref(val)) == 0:
        print(int(round(max(0.0, min(1.0, val.value)) * 100)))
except Exception:
    pass
PY
)"

[[ -z "$BRIGHTNESS" ]] && exit 0

if (( BRIGHTNESS >= 70 )); then
  ICON="$ICON_BRIGHTNESS_HIGH"
  ICON_CLR="$YELLOW"
elif (( BRIGHTNESS >= 35 )); then
  ICON="$ICON_BRIGHTNESS_MED"
  ICON_CLR="$FG"
else
  ICON="$ICON_BRIGHTNESS_LOW"
  ICON_CLR="$MUTED"
fi

sketchybar --set "$NAME" \
  icon="$ICON" \
  icon.color="$ICON_CLR" \
  label="${BRIGHTNESS}%" \
  label.color="$FG" \
  --set brightness.slider slider.percentage="$BRIGHTNESS"

if [[ "$SENDER" == "mouse.clicked" ]]; then
  sketchybar --set "$NAME" popup.drawing=toggle
fi
