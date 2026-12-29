#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

IFACE="en0"

if [[ "$SENDER" == "mouse.exited.global" ]]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

IP="$(ipconfig getifaddr "$IFACE" 2>/dev/null)"
POWER="$(networksetup -getairportpower "$IFACE" 2>/dev/null | awk '{print $NF}')"

if [[ -n "$IP" ]]; then
  ICON="$ICON_WIFI"
  CLR="$CYAN"
elif [[ "$POWER" == "On" ]]; then
  ICON="$ICON_WIFI_WARN"
  CLR="$YELLOW"
else
  ICON="$ICON_WIFI_OFF"
  CLR="$MUTED"
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$CLR" label="" label.drawing=off

if [[ "$SENDER" == "mouse.clicked" ]]; then
  CURRENT="$(sketchybar --query "$NAME" | jq -r '.popup.drawing' 2>/dev/null)"
  if [[ "$CURRENT" == "on" ]]; then
    sketchybar --set "$NAME" popup.drawing=off
    exit 0
  fi

  SSID="$(ipconfig getsummary "$IFACE" 2>/dev/null | awk -F ' : ' '/  SSID : / {print $2}')"
  if [[ -z "$SSID" || "$SSID" == "<redacted>" ]]; then
    SSID="$(networksetup -getairportnetwork "$IFACE" 2>/dev/null | sed 's/^Current Wi-Fi Network: //')"
  fi
  if [[ -z "$SSID" || "$SSID" == *"not associated"* || "$SSID" == "<redacted>" ]]; then
    if [[ -n "$IP" ]]; then
      SSID="Connected (SSID hidden by macOS)"
    else
      SSID="Not connected"
    fi
  fi

  sketchybar \
    --set wifi.ssid label="Network: ${SSID}" \
    --set wifi.ip label="IP (${IFACE}): ${IP:-n/a}" \
    --set "$NAME" popup.drawing=on
fi
