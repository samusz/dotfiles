#!/usr/bin/env bash
# File:        bin/waybar-battery.sh
# Last update: 2026-12-23
# Author:      smuszlak
# License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
# Changes:     Configuration/script in bin/waybar-battery.sh.

set -u

bat_dir="/sys/class/power_supply/BAT0"
cap=$(cat "$bat_dir/capacity" 2>/dev/null || echo "0")
status=$(cat "$bat_dir/status" 2>/dev/null || echo "Unknown")
state_file="/tmp/waybar-bat-low.state"

if [ "$cap" -lt 15 ]; then
  icon=""
elif [ "$cap" -lt 35 ]; then
  icon=""
elif [ "$cap" -lt 65 ]; then
  icon=""
elif [ "$cap" -lt 90 ]; then
  icon=""
else
  icon=""
fi

# Collect Logitech MX peripheral battery details if available
mx3s_info="MX Master 3S: disconnected"
mxkeys_info="MX Keys: disconnected"

for p in /sys/class/power_supply/hidpp_battery_*; do
  [ -e "$p" ] || continue
  p_cap=$(cat "$p/capacity" 2>/dev/null || echo "")
  p_stat=$(cat "$p/status" 2>/dev/null || echo "")
  dev_path=$(readlink -f "$p" 2>/dev/null || true)
  if echo "$dev_path" | grep -qi "B034"; then
    [ -n "$p_cap" ] && mx3s_info="MX Master 3S: ${p_cap}% (${p_stat:-connected})"
  elif echo "$dev_path" | grep -qi "B378"; then
    [ -n "$p_cap" ] && mxkeys_info="MX Keys: ${p_cap}% (${p_stat:-connected})"
  fi
done

# Fallback check via upower if present
if command -v upower >/dev/null 2>&1; then
  while IFS= read -r dev; do
    info=$(upower -i "$dev" 2>/dev/null || true)
    model=$(printf '%s\n' "$info" | awk -F': *' '/model:/ {print $2; exit}')
    pct=$(printf '%s\n' "$info" | awk -F': *' '/percentage:/ {gsub(/%/,"",$2); print $2; exit}')
    if echo "$model" | grep -qi "Master 3S" && echo "$mx3s_info" | grep -q "disconnected" && [ -n "$pct" ]; then
      mx3s_info="MX Master 3S: ${pct}%"
    elif echo "$model" | grep -qiE "MX Keys|Keys S" && echo "$mxkeys_info" | grep -q "disconnected" && [ -n "$pct" ]; then
      mxkeys_info="MX Keys: ${pct}%"
    fi
  done < <(upower -e 2>/dev/null | grep -iE "battery|mouse|keyboard" || true)
fi

css_class="normal"
if [ "$cap" -lt 10 ]; then
  css_class="critical"
  if [ "$status" = "Discharging" ] && [ ! -f "$state_file" ]; then
    touch "$state_file"
    notify-send -u critical -a "Waybar" "Low Battery (${cap}%)" "BAT0 is under 10%. Connect power soon." 2>/dev/null || true
  fi
else
  rm -f "$state_file" 2>/dev/null || true
  [ "$cap" -lt 20 ] && css_class="warning"
fi

tooltip_raw="Laptop (BAT0): ${cap}% (${status})
${mx3s_info}
${mxkeys_info}"

escape_json() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  printf '%s' "$s"
}

printf '{"text":"%s %s%%","tooltip":"%s","class":"%s"}\n' \
  "$icon" "$cap" "$(escape_json "$tooltip_raw")" "$css_class"
