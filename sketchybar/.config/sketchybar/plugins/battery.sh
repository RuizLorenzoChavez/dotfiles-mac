#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

if [[ "$SENDER" == "mouse.exited.global" ]]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

BATT_INFO="$(pmset -g batt 2>/dev/null)"
PERCENTAGE="$(echo "$BATT_INFO" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')"
CHARGING="$(echo "$BATT_INFO" | grep 'AC Power')"
LOW_POWER="$(pmset -g 2>/dev/null | awk '/lowpowermode/{print $2}')"

[[ -z "$PERCENTAGE" ]] && exit 0

if [[ -n "$CHARGING" ]]; then
  ICON="$ICON_BATTERY_CHARGING"
  ICON_CLR="$GREEN"
elif (( PERCENTAGE >= 90 )); then
  ICON="$ICON_BATTERY_100"
  ICON_CLR="$FG"
elif (( PERCENTAGE >= 70 )); then
  ICON="$ICON_BATTERY_80"
  ICON_CLR="$FG"
elif (( PERCENTAGE >= 50 )); then
  ICON="$ICON_BATTERY_60"
  ICON_CLR="$FG"
elif (( PERCENTAGE >= 30 )); then
  ICON="$ICON_BATTERY_40"
  ICON_CLR="$YELLOW"
elif (( PERCENTAGE >= 15 )); then
  ICON="$ICON_BATTERY_20"
  ICON_CLR="$YELLOW"
else
  ICON="$ICON_BATTERY_LOW"
  ICON_CLR="$RED"
fi

LABEL="${PERCENTAGE}%"
if [[ "$LOW_POWER" == "1" ]]; then
  ICON_CLR="$YELLOW"
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$ICON_CLR" label="$LABEL" label.color="$FG"

if [[ "$SENDER" == "mouse.clicked" ]]; then
  CURRENT="$(sketchybar --query "$NAME" | jq -r '.popup.drawing' 2>/dev/null)"
  if [[ "$CURRENT" == "on" ]]; then
    sketchybar --set "$NAME" popup.drawing=off
    exit 0
  fi

  STATUS_LINE="$(echo "$BATT_INFO" | sed -n '2p' | awk -F'; ' '{print $2}' | sed 's/^ *//')"
  REMAIN="$(echo "$BATT_INFO" | sed -n '2p' | awk -F'; ' '{print $3}' | sed 's/ present:.*//')"
  SOURCE_STR="Battery"
  [[ -n "$CHARGING" ]] && SOURCE_STR="AC Power"
  [[ "$LOW_POWER" == "1" ]] && SOURCE_STR="${SOURCE_STR} (Low Power)"

  PWR_DATA="$(system_profiler SPPowerDataType 2>/dev/null)"
  HEALTH="$(echo "$PWR_DATA" | awk -F': ' '/Maximum Capacity:/{print $2; exit}')"
  CYCLES="$(echo "$PWR_DATA" | awk -F': ' '/Cycle Count:/{print $2; exit}')"
  CONDITION="$(echo "$PWR_DATA" | awk -F': ' '/Condition:/{print $2; exit}')"

  sketchybar \
    --set battery.status label="Status: ${STATUS_LINE:-n/a} (${REMAIN:-calculating})" \
    --set battery.source label="Power: ${SOURCE_STR}" \
    --set battery.health label="Health: ${HEALTH:-n/a} · ${CONDITION:-n/a} (${CYCLES:-n/a} cycles)" \
    --set "$NAME" popup.drawing=on
fi
