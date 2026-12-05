#!/usr/bin/env bash
set -euo pipefail

action="${1:-status}"

launch_overskride() {
if command -v overskride >/dev/null 2>&1; then
setsid overskride >/tmp/overskride.log 2>&1 < /dev/null &
elif flatpak info io.github.kaii_lb.Overskride >/dev/null 2>&1; then
setsid flatpak run io.github.kaii_lb.Overskride >/tmp/overskride.log 2>&1 < /dev/null &
else
setsid ghostty -e bluetoothctl >/dev/null 2>&1 < /dev/null &
fi
}

case "$action" in
open)
launch_overskride
;;
off)
setsid -f bluetoothctl power off >/dev/null 2>&1 || true
;;
on)
setsid -f bluetoothctl power on >/dev/null 2>&1 || true
;;
*)
bluetoothctl show | awk '/Powered:/ {print $2}' || true
;;
esac
