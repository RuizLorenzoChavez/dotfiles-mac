#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

if [[ "$SENDER" == "mouse.exited.global" ]]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

# Fast CPU % via ps normalized across logical cores
CORES="$(sysctl -n hw.ncpu 2>/dev/null || echo 1)"
CPU_PCT="$(ps -A -o %cpu | awk -v c="$CORES" 'NR>1{s+=$1} END{v=s/c; if (v>100) v=100; printf "%d", v+0.5}')"

# Fast memory usage % via vm_stat
TOTAL_BYTES="$(sysctl -n hw.memsize 2>/dev/null || echo 0)"
MEM_INFO="$(vm_stat 2>/dev/null | awk -v total="$TOTAL_BYTES" '
  /page size of/ { gsub(/[^0-9]/, "", $8); ps=$8 }
  /Pages active:/ { gsub(/[^0-9]/, "", $3); active=$3 }
  /Pages wired down:/ { gsub(/[^0-9]/, "", $4); wired=$4 }
  /Pages occupied by compressor:/ { gsub(/[^0-9]/, "", $5); comp=$5 }
  END {
    if (ps == 0) ps = 16384
    used = (active + wired + comp) * ps
    pct = (total > 0) ? (used / total) * 100 : 0
    printf "%d %.1f %.0f", pct+0.5, used/1073741824, total/1073741824
  }
')"
read -r MEM_PCT MEM_USED MEM_TOTAL <<< "$MEM_INFO"

# Accent color based on load
LABEL_COLOR="$FG"
if (( CPU_PCT >= 85 || MEM_PCT >= 90 )); then
  LABEL_COLOR="$RED"
elif (( CPU_PCT >= 65 || MEM_PCT >= 75 )); then
  LABEL_COLOR="$YELLOW"
fi

sketchybar --set "$NAME" \
  icon="$ICON_CPU" \
  icon.color="$CYAN" \
  label="${CPU_PCT}% ${ICON_MEM} ${MEM_PCT}%" \
  label.color="$LABEL_COLOR"

if [[ "$SENDER" == "mouse.clicked" ]]; then
  CURRENT="$(sketchybar --query "$NAME" | jq -r '.popup.drawing' 2>/dev/null)"
  if [[ "$CURRENT" == "on" ]]; then
    sketchybar --set "$NAME" popup.drawing=off
    exit 0
  fi

  # Populate popup breakdown on demand only (keeps background polling lightweight)
  CPU_LINE="$(top -l 1 -n 0 2>/dev/null | awk -F'[:, ]+' '/CPU usage:/ {printf "User %s  Sys %s  Idle %s", $3, $5, $7}')"
  LOAD_AVG="$(sysctl -n vm.loadavg 2>/dev/null | awk '{printf "%s %s %s", $2, $3, $4}')"

  sketchybar \
    --set cpu_mem.cpu label="${CPU_LINE:-${CPU_PCT}% total}" \
    --set cpu_mem.mem label="Memory: ${MEM_USED} / ${MEM_TOTAL} GB (${MEM_PCT}%)" \
    --set cpu_mem.load label="Load avg: ${LOAD_AVG:-n/a}" \
    --set "$NAME" popup.drawing=on
fi
