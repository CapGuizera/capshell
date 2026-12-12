#!/usr/bin/env bash
# capshell installer (Quickshell bar for Hyprland + HyDE).
#
#   ./install.sh            install, then ask whether to switch bars now
#   ./install.sh --now      install and switch from Waybar to capshell right away
#   ./install.sh --no-deps  do not try to install packages
#
# Nothing from HyDE is deleted: Waybar stays installed and "capshell use-waybar" brings it back.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}"
DEST="$CFG/quickshell/capshell"
BIN="$HOME/.local/bin"
STAMP="$(date +%Y%m%d-%H%M%S)"
NOW=0
DEPS=1
for a in "$@"; do
    case "$a" in
    --now) NOW=1 ;;
    --no-deps) DEPS=0 ;;
    -h | --help)
        sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    esac
done

c_ok() { printf '\033[1;32m ok\033[0m  %s\n' "$*"; }
c_info() { printf '\033[1;34m ::\033[0m  %s\n' "$*"; }
c_warn() { printf '\033[1;33m !!\033[0m  %s\n' "$*"; }
c_err() { printf '\033[1;31m xx\033[0m  %s\n' "$*"; }

echo
printf '\033[1m  capshell - installer\033[0m\n\n'

# ---------------------------------------------------------------- checks
if [ "$(id -u)" -eq 0 ]; then
    c_err "do not run as root (no sudo). The installer only asks for your password to install packages."
    exit 1
fi
if ! command -v hyprctl >/dev/null; then
    c_err "Hyprland not found. Install Hyprland + HyDE first (see the README)."
    exit 1
fi
if [ ! -d "$CFG/hyde" ] && ! command -v hyde-shell >/dev/null; then
    c_warn "HyDE not found. The bar works, but theme colors and the HyDE menu depend on it."
fi

# ---------------------------------------------------------------- packages
PKGS=(quickshell python networkmanager cava inter-font ttf-jetbrains-mono qt6-svg qt6-5compat)
OPT=(bluez bluez-utils pavucontrol blueman zenity imagemagick)
if [ "$DEPS" -eq 1 ] && command -v pacman >/dev/null; then
    missing=()
    for p in "${PKGS[@]}"; do pacman -Qq "$p" >/dev/null 2>&1 || missing+=("$p"); done
    if [ ${#missing[@]} -gt 0 ]; then
        c_info "missing packages: ${missing[*]}"
        sudo pacman -S --needed "${missing[@]}"
    fi
    c_ok "dependencies installed"
    optmiss=()
    for p in "${OPT[@]}"; do pacman -Qq "$p" >/dev/null 2>&1 || optmiss+=("$p"); done
    [ ${#optmiss[@]} -gt 0 ] && c_info "optional (Bluetooth, settings apps, avatar picker): sudo pacman -S ${optmiss[*]}"
fi
command -v qs >/dev/null || {
    c_err "quickshell (qs) is not installed: sudo pacman -S quickshell"
    exit 1
}

# ---------------------------------------------------------------- files
if [ -e "$DEST" ] && [ ! -L "$DEST" ]; then
    mv "$DEST" "$DEST.bak-$STAMP"
    c_info "previous version kept in $DEST.bak-$STAMP"
fi
rm -f "$DEST" 2>/dev/null || true
mkdir -p "$(dirname "$DEST")" "$BIN" "$CFG/capshell" "$CACHE/capshell"
cp -r "$HERE/quickshell" "$DEST"
chmod +x "$DEST"/scripts/*.py "$DEST"/scripts/*.sh
install -m 755 "$HERE/bin/capshell" "$BIN/capshell"
c_ok "bar copied to $DEST"
c_ok "command installed as $BIN/capshell"

if [ ! -f "$CFG/capshell/config.json" ]; then
    cp "$HERE/config.example.json" "$CFG/capshell/config.json"
    c_ok "config created at $CFG/capshell/config.json"
fi
if [ ! -f "$CFG/capshell/colors.json" ]; then
    printf '{\n    "accent": "wallpaper",\n    "background": "wallpaper"\n}\n' >"$CFG/capshell/colors.json"
fi

# colors: wallbash template (HyDE re-renders it on every theme/wallpaper change)
if [ -d "$CFG/hyde" ]; then
    mkdir -p "$CFG/hyde/wallbash/always"
    cp "$HERE/wallbash/capshell.dcol" "$CFG/hyde/wallbash/always/capshell.dcol"
    python3 -I "$HERE/tools/render-colors.py" "$HERE/wallbash/capshell.dcol" >/dev/null 2>&1 &&
        c_ok "current theme colors applied (they follow the theme/wallpaper shortcuts)" ||
        c_warn "could not read the current colors; they will show up on the next wallpaper change"
fi

# ---------------------------------------------------------------- Hyprland
HL="$CFG/hypr/hyprland.lua"
if [ -f "$HL" ]; then
    cp "$HERE/hypr/capshell.lua" "$CFG/hypr/capshell.lua"
    if ! grep -q 'require, "capshell"' "$HL"; then
        cp "$HL" "$HL.bak-capshell-$STAMP"
        printf '\n-- capshell (Quickshell bar). To turn it off, delete the line below.\npcall(require, "capshell")\n' >>"$HL"
        c_ok "hyprland.lua: capshell line added (backup: $HL.bak-capshell-$STAMP)"
    else
        c_ok "hyprland.lua already loads capshell"
    fi
else
    UP="$CFG/hypr/userprefs.conf"
    touch "$UP"
    if ! grep -q "capshell" "$UP"; then
        cp "$UP" "$UP.bak-capshell-$STAMP"
        cat >>"$UP" <<'EOF'

# capshell (Quickshell bar). To turn it off, delete this block.
exec-once = sleep 3 && ~/.local/bin/capshell autostart
layerrule = blur, ^(capshell-bar|capshell-popup)$
layerrule = ignorealpha 0, ^(capshell-bar|capshell-popup)$
layerrule = noanim, ^(capshell-popup)$
windowrule = float, title:^(capshell: choose avatar)$
windowrule = center, title:^(capshell: choose avatar)$
EOF
        c_ok "userprefs.conf: capshell block added (older hyprlang config)"
    fi
fi

case ":$PATH:" in
*":$BIN:"*) ;;
*) c_warn "$BIN is not in PATH. HyDE usually adds it; if 'capshell' is not found, use the full path." ;;
esac

echo
if [ "$NOW" -eq 0 ] && [ -t 0 ]; then
    read -rp "  Switch from Waybar to capshell now? [Y/n] " r
    case "${r,,}" in n | no | nao) NOW=0 ;; *) NOW=1 ;; esac
fi
if [ "$NOW" -eq 1 ] && [ -n "${WAYLAND_DISPLAY:-}" ]; then
    "$BIN/capshell" use-capshell
    c_ok "done! To go back to Waybar at any time: capshell use-waybar"
else
    c_info "whenever you want: capshell use-capshell   (or log out and back in)"
fi
echo
