#!/usr/bin/env bash
# Removes capshell and brings HyDE's Waybar back.
#   ./uninstall.sh          remove (keeps ~/.config/capshell: config, colors, avatar)
#   ./uninstall.sh --purge  also remove config and cache
set -uo pipefail

CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}"

if command -v capshell >/dev/null || [ -x "$HOME/.local/bin/capshell" ]; then
    "$HOME/.local/bin/capshell" use-waybar
fi
rm -f "$CFG/capshell/mode"

rm -rf "$CFG/quickshell/capshell"
rm -f "$HOME/.local/bin/capshell" "$CFG/hyde/wallbash/always/capshell.dcol" \
    "$CACHE/hyde/wallbash/capshell.json" "$CFG/hypr/capshell.lua"

HL="$CFG/hypr/hyprland.lua"
if [ -f "$HL" ] && grep -q 'require, "capshell"' "$HL"; then
    sed -i '/^-- capshell (barra Quickshell)/d; /^-- capshell (Quickshell bar)/d; /^pcall(require, "capshell")$/d' "$HL"
fi
UP="$CFG/hypr/userprefs.conf"
if [ -f "$UP" ] && grep -q capshell "$UP"; then
    sed -i '/^# capshell (barra Quickshell)/d; /^# capshell (Quickshell bar)/d; /capshell/d' "$UP"
fi

if [ "${1:-}" = "--purge" ]; then
    rm -rf "$CFG/capshell" "$CACHE/capshell"
fi
echo " ok  capshell removed; HyDE's Waybar is back."
