#!/usr/bin/env bash
# File:        bin/waybar-bt.sh
# Last update: 2026-12-23
# Author:      smuszlak
# License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
# Changes:     Bluetooth status and GUI launcher for Waybar.

set -euo pipefail

action="${1:-waybar}"

launch_bt_gui() {
if command -v overskride >/dev/null 2>&1; then
setsid overskride >/tmp/overskride.log 2>&1 < /dev/null &
elif flatpak info io.github.kaii_lb.Overskride >/dev/null 2>&1; then
setsid flatpak run io.github.kaii_lb.Overskride >/tmp/overskride.log 2>&1 < /dev/null &
else
setsid ghostty -e bluetoothctl >/dev/null 2>&1 < /dev/null &
fi
}

powered_state() {
bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2}' || true
}

connected_devices() {
bluetoothctl devices Connected 2>/dev/null | cut -d' ' -f3- | paste -sd ', ' - || true
}

case "$action" in
open)
launch_bt_gui
;;
off)
setsid -f bluetoothctl power off >/dev/null 2>&1 || true
;;
on)
setsid -f bluetoothctl power on >/dev/null 2>&1 || true
;;
*)
pwr="$(powered_state)"
devs="$(connected_devices)"
if [ "$pwr" = "yes" ]; then
  if [ -n "$devs" ]; then
    printf '{"text":" 󰂱 ","tooltip":"Bluetooth connected: %s (click for Overskride)"}\n' "$devs"
  else
    printf '{"text":" 󰂯 ","tooltip":"Bluetooth on (click for Overskride)"}\n'
  fi
else
  printf '{"text":" 󰂲 ","tooltip":"Bluetooth off (right-click or use Overskride to enable)"}\n'
fi
;;
esac
