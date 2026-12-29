#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

# Optional: pin your exact ZMK keyboard Bluetooth name (case-insensitive substring).
# Leave empty to auto-detect ZMK/split/keyboard devices.
ZMK_DEVICE_NAME="${ZMK_DEVICE_NAME:-}"

if [[ "$SENDER" == "mouse.exited.global" ]]; then
  sketchybar --set "$NAME" popup.drawing=off
  exit 0
fi

# Collect structured Bluetooth + HID battery data via Python
JSON_OUT="$(python3 - "$ZMK_DEVICE_NAME" <<'PY'
import json, re, subprocess, sys

target = sys.argv[1].strip().lower()
kb_re = re.compile(r"(zmk|corne|lily|sofle|sweep|totem|glove|moonlander|voyager|ferris|kyria|cantor|split|keyboard|kb|tactical)", re.I)

def run(cmd):
    try:
        return subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True, timeout=6)
    except Exception:
        return ""

def pct_num(val):
    if val is None:
        return None
    m = re.search(r"(\d+)", str(val))
    return int(m.group(1)) if m else None

def iter_bt_devices(section):
    if isinstance(section, list):
        for item in section:
            if isinstance(item, dict):
                for name, info in item.items():
                    if isinstance(info, dict):
                        yield name, info
    elif isinstance(section, dict):
        for name, info in section.items():
            if isinstance(info, dict):
                yield name, info

bt_state = "unknown"
connected = []
disconnected = []

raw_bt = run(["system_profiler", "SPBluetoothDataType", "-json"])
if raw_bt:
    try:
        data = json.loads(raw_bt)
        bt_list = data.get("SPBluetoothDataType", [])
        if bt_list and isinstance(bt_list[0], dict):
            ctrl = bt_list[0].get("controller_properties", {})
            st = str(ctrl.get("controller_state", "")).lower()
            if "on" in st:
                bt_state = "on"
            elif "off" in st:
                bt_state = "off"
            for name, info in iter_bt_devices(bt_list[0].get("device_connected", [])):
                connected.append({
                    "name": name,
                    "connected": True,
                    "minor": str(info.get("device_minorType", "")),
                    "main": pct_num(info.get("device_batteryLevelMain") or info.get("device_batteryLevel")),
                    "left": pct_num(info.get("device_batteryLevelLeft")),
                    "right": pct_num(info.get("device_batteryLevelRight")),
                    "case": pct_num(info.get("device_batteryLevelCase")),
                })
            for name, info in iter_bt_devices(bt_list[0].get("device_not_connected", [])):
                disconnected.append({
                    "name": name,
                    "connected": False,
                    "minor": str(info.get("device_minorType", "")),
                    "main": pct_num(info.get("device_batteryLevelMain") or info.get("device_batteryLevel")),
                    "left": pct_num(info.get("device_batteryLevelLeft")),
                    "right": pct_num(info.get("device_batteryLevelRight")),
                    "case": pct_num(info.get("device_batteryLevelCase")),
                })
    except Exception:
        pass

# Also check IORegistry for HID/BLE keyboard battery entries (ZMK split halves often appear here)
hid_entries = []
raw_io = run(["ioreg", "-r", "-l", "-k", "BatteryPercent"])
if raw_io:
    blocks = raw_io.split("+-o ")
    for blk in blocks[1:]:
        prod_m = re.search(r'"Product"\s*=\s*"([^"]+)"', blk)
        name = prod_m.group(1) if prod_m else ""
        if not name or "apple internal" in name.lower():
            continue
        b_main = re.search(r'"BatteryPercent"\s*=\s*(\d+)', blk)
        b_left = re.search(r'"BatteryPercentLeft"\s*=\s*(\d+)', blk)
        b_right = re.search(r'"BatteryPercentRight"\s*=\s*(\d+)', blk)
        b_case = re.search(r'"BatteryPercentCase"\s*=\s*(\d+)', blk)
        if b_main or b_left or b_right:
            hid_entries.append({
                "name": name,
                "connected": True,
                "minor": "Keyboard",
                "main": int(b_main.group(1)) if b_main else None,
                "left": int(b_left.group(1)) if b_left else None,
                "right": int(b_right.group(1)) if b_right else None,
                "case": int(b_case.group(1)) if b_case else None,
                "source": "ioreg",
            })

# Merge: if two HID entries share the same keyboard name, treat them as split halves (left/right)
hid_by_name = {}
for h in hid_entries:
    hid_by_name.setdefault(h["name"], []).append(h)

for name, entries in hid_by_name.items():
    if any(d["name"] == name for d in connected):
        continue
    if len(entries) >= 2 and entries[0]["left"] is None and entries[0]["right"] is None:
        connected.append({
            "name": name,
            "connected": True,
            "minor": "Keyboard",
            "main": None,
            "left": entries[0]["main"],
            "right": entries[1]["main"],
            "case": None,
        })
    else:
        connected.append(entries[0])

# Pick the best keyboard/ZMK entry for the compact bar readout
def is_kb(dev):
    nm = dev["name"].lower()
    if target:
        return target in nm
    return ("keyboard" in dev.get("minor", "").lower()) or bool(kb_re.search(nm))

kb = None
for dev in connected:
    if is_kb(dev) and (dev["left"] is not None or dev["right"] is not None or dev["main"] is not None):
        kb = dev
        break

print(json.dumps({
    "bt_state": bt_state,
    "connected_count": len(connected),
    "kb": kb,
    "devices": connected + [d for d in disconnected if any(d[k] is not None for k in ("main", "left", "right", "case")) or target and target in d["name"].lower()],
}))
PY
)"

BT_STATE="$(echo "$JSON_OUT" | jq -r '.bt_state // "unknown"' 2>/dev/null)"
CONN_COUNT="$(echo "$JSON_OUT" | jq -r '.connected_count // 0' 2>/dev/null)"
KB_JSON="$(echo "$JSON_OUT" | jq -c '.kb // empty' 2>/dev/null)"

batt_color() {
  local val="$1"
  if (( val <= 15 )); then
    echo "$RED"
  elif (( val <= 30 )); then
    echo "$YELLOW"
  else
    echo "$CYAN"
  fi
}

if [[ "$BT_STATE" == "off" ]]; then
  sketchybar --set "$NAME" \
    icon="$ICON_BLUETOOTH_OFF" \
    icon.color="$MUTED" \
    icon.padding_right=10 \
    label="" \
    label.drawing=off
elif [[ -n "$KB_JSON" ]]; then
  L="$(echo "$KB_JSON" | jq -r '.left // empty')"
  R="$(echo "$KB_JSON" | jq -r '.right // empty')"
  M="$(echo "$KB_JSON" | jq -r '.main // empty')"

  if [[ -n "$L" && -n "$R" ]]; then
    MIN=$(( L < R ? L : R ))
    CLR="$(batt_color "$MIN")"
    sketchybar --set "$NAME" \
      icon="$ICON_KEYBOARD" \
      icon.color="$CLR" \
      icon.padding_right=3 \
      label="L${L} R${R}" \
      label.color="$FG" \
      label.drawing=on
  elif [[ -n "$L" ]]; then
    CLR="$(batt_color "$L")"
    sketchybar --set "$NAME" \
      icon="$ICON_KEYBOARD" \
      icon.color="$CLR" \
      icon.padding_right=3 \
      label="L${L}%" \
      label.color="$FG" \
      label.drawing=on
  elif [[ -n "$R" ]]; then
    CLR="$(batt_color "$R")"
    sketchybar --set "$NAME" \
      icon="$ICON_KEYBOARD" \
      icon.color="$CLR" \
      icon.padding_right=3 \
      label="R${R}%" \
      label.color="$FG" \
      label.drawing=on
  elif [[ -n "$M" ]]; then
    CLR="$(batt_color "$M")"
    sketchybar --set "$NAME" \
      icon="$ICON_KEYBOARD" \
      icon.color="$CLR" \
      icon.padding_right=3 \
      label="${M}%" \
      label.color="$FG" \
      label.drawing=on
  fi
elif (( CONN_COUNT > 0 )); then
  sketchybar --set "$NAME" \
    icon="$ICON_BLUETOOTH_ACTIVE" \
    icon.color="$BLUE" \
    icon.padding_right=10 \
    label="" \
    label.drawing=off
else
  sketchybar --set "$NAME" \
    icon="$ICON_BLUETOOTH" \
    icon.color="$MUTED" \
    icon.padding_right=10 \
    label="" \
    label.drawing=off
fi

# Handle popup toggle on click
if [[ "$SENDER" == "mouse.clicked" ]]; then
  CURRENT="$(sketchybar --query "$NAME" | jq -r '.popup.drawing' 2>/dev/null)"
  if [[ "$CURRENT" == "on" ]]; then
    sketchybar --set "$NAME" popup.drawing=off
    exit 0
  fi

  # Remove old dynamic popup entries
  sketchybar --remove '/bluetooth\.dev\..*/' >/dev/null 2>&1

  IDX=0
  while IFS= read -r row; do
    [[ -z "$row" ]] && continue
    D_NAME="$(echo "$row" | jq -r '.name')"
    D_CONN="$(echo "$row" | jq -r '.connected')"
    D_MAIN="$(echo "$row" | jq -r '.main // empty')"
    D_LEFT="$(echo "$row" | jq -r '.left // empty')"
    D_RIGHT="$(echo "$row" | jq -r '.right // empty')"
    D_CASE="$(echo "$row" | jq -r '.case // empty')"
    D_MINOR="$(echo "$row" | jq -r '.minor // ""')"

    PARTS=()
    [[ -n "$D_LEFT" ]]  && PARTS+=("L:${D_LEFT}%")
    [[ -n "$D_RIGHT" ]] && PARTS+=("R:${D_RIGHT}%")
    [[ -n "$D_CASE" ]]  && PARTS+=("C:${D_CASE}%")
    [[ ${#PARTS[@]} -eq 0 && -n "$D_MAIN" ]] && PARTS+=("${D_MAIN}%")

    BATT_STR="${PARTS[*]}"
    if [[ "$D_CONN" == "true" ]]; then
      CLR="$GREEN"
      [[ -z "$BATT_STR" ]] && BATT_STR="Connected"
    else
      CLR="$MUTED"
      [[ -n "$BATT_STR" ]] && BATT_STR="${BATT_STR} (last)" || BATT_STR="Disconnected"
    fi

    DEV_ICON="$ICON_BLUETOOTH"
    case "$(echo "$D_NAME $D_MINOR" | tr '[:upper:]' '[:lower:]')" in
      *keyboard*|*zmk*|*corne*|*lily*|*sofle*|*glove*|*split*) DEV_ICON="$ICON_KEYBOARD" ;;
      *pod*|*headphone*|*airpod*|*audio*) DEV_ICON="$ICON_HEADPHONES" ;;
    esac

    ITEM="bluetooth.dev.${IDX}"
    sketchybar --add item "$ITEM" "popup.${NAME}" \
      --set "$ITEM" \
        icon="$DEV_ICON" \
        icon.color="$CLR" \
        icon.padding_left=10 \
        icon.padding_right=6 \
        label="${D_NAME}  ${BATT_STR}" \
        label.color="$FG" \
        label.padding_right=10 \
        background.drawing=off \
        click_script="open 'x-apple.systempreferences:com.apple.BluetoothSettings'; sketchybar --set bluetooth popup.drawing=off"
    IDX=$((IDX + 1))
  done < <(echo "$JSON_OUT" | jq -c '.devices[]' 2>/dev/null)

  if (( IDX == 0 )); then
    sketchybar --add item bluetooth.dev.0 "popup.${NAME}" \
      --set bluetooth.dev.0 \
        icon="$ICON_BLUETOOTH" \
        icon.color="$MUTED" \
        icon.padding_left=10 \
        label="No Bluetooth batteries reported" \
        label.color="$MUTED" \
        label.padding_right=10 \
        click_script="open 'x-apple.systempreferences:com.apple.BluetoothSettings'; sketchybar --set bluetooth popup.drawing=off"
  fi

  sketchybar --set "$NAME" popup.drawing=on
fi
