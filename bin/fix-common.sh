#!/usr/bin/env bash
# File:        bin/fix-common.sh
# Last update: 2026-12-30
# Author:      smuszlak
# License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
# Changes:     Linux/niri troubleshooting helper (bt, audio, waybar, clipboard, power).

set -u

cmd="${1:-help}"

fix_bt() {
  echo "==> Unblocking Bluetooth..."
  sudo rfkill unblock bluetooth 2>/dev/null || true

  if ! timeout -k 2 5 bluetoothctl show 2>/dev/null | grep -q "Controller"; then
    echo "==> Controller missing or hung — resetting USB device 3-10..."
    if [ -e /sys/bus/usb/devices/3-10/authorized ]; then
      echo 0 | sudo tee /sys/bus/usb/devices/3-10/authorized >/dev/null
      sleep 1
      echo 1 | sudo tee /sys/bus/usb/devices/3-10/authorized >/dev/null
    fi
    sudo rfkill unblock bluetooth 2>/dev/null || true
    sudo systemctl restart bluetooth.service
    sleep 1
  fi

  echo "==> Enabling LE and powering on adapter..."
  sudo btmgmt le on >/dev/null 2>&1 || true
  timeout -k 2 5 bluetoothctl power on || true

  echo "==> Connected Bluetooth devices:"
  timeout -k 2 5 bluetoothctl devices Connected || true

  echo "==> Logitech / uhid input & battery nodes:"
  grep -E "Name:|Handlers=|Phys=" /proc/bus/input/devices | grep -i -E "mx|logitech|bluetooth|uhid" -B 1 -A 1 || true
  ls -1 /sys/class/power_supply/hidpp_battery_* 2>/dev/null || echo "No hidpp_battery_* nodes found yet."
}

fix_audio() {
  echo "==> Restarting PipeWire & WirePlumber..."
  systemctl --user restart pipewire pipewire-pulse wireplumber
  sleep 1

  echo "==> Setting Jabra Link 390 as default sink/source..."
  pactl set-default-sink "alsa_output.usb-_Jabra_Link_390_6CFBED793C13-00.analog-stereo" 2>/dev/null || true
  pactl set-default-source "alsa_input.usb-_Jabra_Link_390_6CFBED793C13-00.mono-fallback" 2>/dev/null || true
  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0 2>/dev/null || true

  echo "==> Audio status:"
  wpctl status | grep -E "Sinks:|Sources:|Default Configured" -A 4 || true
}

fix_waybar() {
  echo "==> Restarting Waybar..."
  if systemctl --user list-unit-files waybar.service 2>/dev/null | grep -q "^waybar\.service"; then
    systemctl --user stop waybar.service 2>/dev/null || true
    pkill -x waybar 2>/dev/null || true
    sleep 0.3
    systemctl --user reset-failed waybar.service 2>/dev/null || true
    if [ -n "${WAYLAND_DISPLAY:-}" ]; then
      dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP 2>/dev/null || true
    fi
    if ! systemctl --user start waybar.service; then
      echo "==> waybar.service failed — falling back to direct launch..."
      setsid waybar >/tmp/waybar.log 2>&1 </dev/null &
    fi
  else
    pkill -x waybar 2>/dev/null || true
    sleep 0.3
    setsid waybar >/tmp/waybar.log 2>&1 </dev/null &
  fi
  sleep 1
  pgrep -ax waybar || echo "Waybar failed to start — check 'journalctl --user -u waybar.service -n 30' or /tmp/waybar.log"
}

fix_clipboard() {
  echo "==> Resetting Wayland / XWayland clipboard (niri)..."

  if command -v xwayland-satellite >/dev/null 2>&1; then
    echo "==> Restarting xwayland-satellite..."
    if systemctl --user list-unit-files 2>/dev/null | grep -q "^xwayland-satellite"; then
      systemctl --user restart xwayland-satellite 2>/dev/null || true
    else
      pkill -f "[x]wayland-satellite" 2>/dev/null || true
      sleep 0.3
      setsid xwayland-satellite >/tmp/xwayland-satellite.log 2>&1 </dev/null &
      sleep 0.5
    fi
    pgrep -af "[x]wayland-satellite" || echo "xwayland-satellite not running — check /tmp/xwayland-satellite.log"
  fi

  if command -v wl-clip-persist >/dev/null 2>&1; then
    echo "==> Restarting wl-clip-persist..."
    pkill -f "[w]l-clip-persist" 2>/dev/null || true
    sleep 0.2
    setsid wl-clip-persist --clipboard both >/tmp/wl-clip-persist.log 2>&1 </dev/null &
    sleep 0.3
    pgrep -af "[w]l-clip-persist" || echo "wl-clip-persist failed to start — check /tmp/wl-clip-persist.log"
  else
    echo "==> Tip: install 'wl-clip-persist' to keep Wayland clipboard alive after closing/switching apps."
  fi

  if command -v wl-copy >/dev/null 2>&1 && command -v wl-paste >/dev/null 2>&1; then
    echo "==> Clearing stuck Wayland clipboard offers & verifying round-trip..."
    timeout -k 1 2 wl-copy --clear 2>/dev/null || true
    timeout -k 1 2 wl-copy --primary --clear 2>/dev/null || true
    printf '%s' "clipboard-ok" | timeout -k 1 2 wl-copy 2>/dev/null || true
    if [ "$(timeout -k 1 2 wl-paste --no-newline 2>/dev/null || true)" = "clipboard-ok" ]; then
      timeout -k 1 2 wl-copy --clear 2>/dev/null || true
      echo "==> Wayland clipboard OK (DISPLAY=${DISPLAY:-unset}, WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-unset})"
    else
      echo "==> Wayland clipboard self-test failed (WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-unset})"
    fi
  fi
}

show_power_summary() {
  local profile epp turbo cap status cur volt watts br max_br pct
  profile=$(cat /sys/firmware/acpi/platform_profile 2>/dev/null || echo "n/a")
  epp=$(cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference 2>/dev/null || echo "n/a")
  turbo=$(cat /sys/devices/system/cpu/intel_pstate/no_turbo 2>/dev/null || echo "n/a")
  cap=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo "?")
  status=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null || echo "?")
  cur=$(cat /sys/class/power_supply/BAT0/current_now 2>/dev/null || echo "0")
  volt=$(cat /sys/class/power_supply/BAT0/voltage_now 2>/dev/null || echo "0")
  watts=$(awk -v c="$cur" -v v="$volt" 'BEGIN { printf "%.1fW", (c * v) / 1e12 }')
  if [ -r /sys/class/backlight/intel_backlight/brightness ] && [ -r /sys/class/backlight/intel_backlight/max_brightness ]; then
    br=$(cat /sys/class/backlight/intel_backlight/brightness)
    max_br=$(cat /sys/class/backlight/intel_backlight/max_brightness)
    pct=$(( br * 100 / max_br ))
  else
    pct="?"
  fi
  echo "Battery: ${cap}% (${status}, ${watts}) | Profile: ${profile} | EPP: ${epp} | no_turbo: ${turbo} | Brightness: ${pct}%"
}

set_powersave() {
  echo "==> Enabling powersave mode..."
  if [ -w /sys/firmware/acpi/platform_profile ] || [ -e /sys/firmware/acpi/platform_profile ]; then
    echo quiet | sudo tee /sys/firmware/acpi/platform_profile >/dev/null || true
  fi
  if [ -e /sys/devices/system/cpu/intel_pstate/no_turbo ]; then
    echo 1 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo >/dev/null || true
  fi
  echo power | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference >/dev/null 2>&1 || true

  if [ -r /sys/class/backlight/intel_backlight/brightness ] && [ -r /sys/class/backlight/intel_backlight/max_brightness ]; then
    local br max_br target
    br=$(cat /sys/class/backlight/intel_backlight/brightness)
    max_br=$(cat /sys/class/backlight/intel_backlight/max_brightness)
    target=$(( max_br * 25 / 100 ))
    if [ "$br" -gt "$target" ]; then
      echo "$target" | sudo tee /sys/class/backlight/intel_backlight/brightness >/dev/null || true
    fi
  fi

  show_power_summary
}

set_normal() {
  echo "==> Restoring normal (balanced) mode..."
  if [ -e /sys/firmware/acpi/platform_profile ]; then
    echo balanced | sudo tee /sys/firmware/acpi/platform_profile >/dev/null || true
  fi
  if [ -e /sys/devices/system/cpu/intel_pstate/no_turbo ]; then
    echo 0 | sudo tee /sys/devices/system/cpu/intel_pstate/no_turbo >/dev/null || true
  fi
  echo balance_performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference >/dev/null 2>&1 || true

  if [ -r /sys/class/backlight/intel_backlight/brightness ] && [ -r /sys/class/backlight/intel_backlight/max_brightness ]; then
    local br max_br low target
    br=$(cat /sys/class/backlight/intel_backlight/brightness)
    max_br=$(cat /sys/class/backlight/intel_backlight/max_brightness)
    low=$(( max_br * 40 / 100 ))
    target=$(( max_br * 70 / 100 ))
    if [ "$br" -lt "$low" ]; then
      echo "$target" | sudo tee /sys/class/backlight/intel_backlight/brightness >/dev/null || true
    fi
  fi

  show_power_summary
}

toggle_power() {
  local turbo epp
  turbo=$(cat /sys/devices/system/cpu/intel_pstate/no_turbo 2>/dev/null || echo "0")
  epp=$(cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference 2>/dev/null || echo "")
  if [ "$turbo" = "1" ] || [ "$epp" = "power" ]; then
    set_normal
  else
    set_powersave
  fi
}

show_status() {
  echo "--- Bluetooth ---"
  timeout -k 2 5 bluetoothctl show 2>/dev/null | grep -E "Controller|Powered" || echo "No controller"
  timeout -k 2 5 bluetoothctl devices Connected 2>/dev/null || true
  echo "--- Audio ---"
  pactl get-default-sink 2>/dev/null || true
  pactl get-default-source 2>/dev/null || true
  echo "--- Waybar ---"
  pgrep -ax waybar || echo "Waybar not running"
  echo "--- Clipboard / XWayland ---"
  pgrep -af "[x]wayland-satellite" || echo "xwayland-satellite not running"
  pgrep -af "[w]l-clip-persist" || echo "wl-clip-persist not running (not installed or stopped)"
  echo "WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-unset} DISPLAY=${DISPLAY:-unset}"
  echo "--- Power / Thermals ---"
  show_power_summary
  sensors 2>/dev/null | grep -E "Package id 0:|fan1:" || true
}

case "$cmd" in
  bt)                   fix_bt ;;
  audio)                fix_audio ;;
  waybar)               fix_waybar ;;
  clip|clipboard)       fix_clipboard ;;
  powersave|eco|bat)    set_powersave ;;
  normal|balanced)      set_normal ;;
  power)                toggle_power ;;
  all)                  fix_bt; fix_audio; fix_waybar; fix_clipboard ;;
  status)               show_status ;;
  *)
    echo "Usage: $(basename "$0") {bt|audio|waybar|clipboard|powersave|normal|power|all|status}"
    exit 1
    ;;
esac
