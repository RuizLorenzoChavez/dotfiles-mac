#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

[[ -z "$PERCENTAGE" ]] && exit 0

python3 - "$PERCENTAGE" <<'PY'
import ctypes, sys
pct = max(0.0, min(100.0, float(sys.argv[1]))) / 100.0
ds = ctypes.CDLL("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices")
cg = ctypes.CDLL("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics")
cg.CGMainDisplayID.restype = ctypes.c_uint32
did = cg.CGMainDisplayID()
ds.DisplayServicesSetBrightness(did, ctypes.c_float(pct))
PY

if (( PERCENTAGE >= 70 )); then
  ICON="$ICON_BRIGHTNESS_HIGH"
  ICON_CLR="$YELLOW"
elif (( PERCENTAGE >= 35 )); then
  ICON="$ICON_BRIGHTNESS_MED"
  ICON_CLR="$FG"
else
  ICON="$ICON_BRIGHTNESS_LOW"
  ICON_CLR="$MUTED"
fi

sketchybar --set brightness \
  icon="$ICON" \
  icon.color="$ICON_CLR" \
  label="${PERCENTAGE}%"
