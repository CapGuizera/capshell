#!/usr/bin/env bash
# Instalador do capshell (barra Quickshell para Hyprland + HyDE).
#
#   ./install.sh          instala e pergunta se ja quer trocar a barra
#   ./install.sh --now    instala e ja troca a waybar pela capshell
#   ./install.sh --no-deps  nao tenta instalar pacotes
#
# Nada do HyDE e apagado: a waybar continua instalada e "capshell use-waybar" volta para ela.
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
printf '\033[1m  capshell - instalador\033[0m\n\n'

# ---------------------------------------------------------------- checagens
if [ "$(id -u)" -eq 0 ]; then
    c_err "nao rode como root (sem sudo). O instalador pede a senha so para instalar pacotes."
    exit 1
fi
if ! command -v hyprctl >/dev/null; then
    c_err "Hyprland nao encontrado. Instale o Hyprland + HyDE primeiro (veja o README)."
    exit 1
fi
if [ ! -d "$CFG/hyde" ] && ! command -v hyde-shell >/dev/null; then
    c_warn "HyDE nao encontrado. A barra funciona, mas as cores do tema e o menu do HyDE dependem dele."
fi

# ---------------------------------------------------------------- pacotes
PKGS=(quickshell python networkmanager cava inter-font ttf-jetbrains-mono qt6-svg qt6-5compat)
OPT=(bluez bluez-utils pavucontrol blueman)
if [ "$DEPS" -eq 1 ] && command -v pacman >/dev/null; then
    missing=()
    for p in "${PKGS[@]}"; do pacman -Qq "$p" >/dev/null 2>&1 || missing+=("$p"); done
    if [ ${#missing[@]} -gt 0 ]; then
        c_info "pacotes que faltam: ${missing[*]}"
        sudo pacman -S --needed "${missing[@]}"
    fi
    c_ok "dependencias instaladas"
    optmiss=()
    for p in "${OPT[@]}"; do pacman -Qq "$p" >/dev/null 2>&1 || optmiss+=("$p"); done
    [ ${#optmiss[@]} -gt 0 ] && c_info "opcionais (Bluetooth e telas de ajuste): sudo pacman -S ${optmiss[*]}"
fi
command -v qs >/dev/null || {
    c_err "quickshell (qs) nao esta instalado: sudo pacman -S quickshell"
    exit 1
}

# ---------------------------------------------------------------- arquivos
if [ -e "$DEST" ] && [ ! -L "$DEST" ]; then
    mv "$DEST" "$DEST.bak-$STAMP"
    c_info "versao anterior guardada em $DEST.bak-$STAMP"
fi
rm -f "$DEST" 2>/dev/null || true
mkdir -p "$(dirname "$DEST")" "$BIN" "$CFG/capshell" "$CACHE/capshell"
cp -r "$HERE/quickshell" "$DEST"
chmod +x "$DEST"/scripts/*.py
install -m 755 "$HERE/bin/capshell" "$BIN/capshell"
c_ok "barra copiada para $DEST"
c_ok "comando instalado em $BIN/capshell"

if [ ! -f "$CFG/capshell/config.json" ]; then
    cp "$HERE/config.example.json" "$CFG/capshell/config.json"
    c_ok "config criado em $CFG/capshell/config.json"
fi

# cores: template do wallbash (o HyDE regenera a cada troca de tema/wallpaper)
if [ -d "$CFG/hyde" ]; then
    mkdir -p "$CFG/hyde/wallbash/always"
    cp "$HERE/wallbash/capshell.dcol" "$CFG/hyde/wallbash/always/capshell.dcol"
    python3 -I "$HERE/tools/render-colors.py" "$HERE/wallbash/capshell.dcol" >/dev/null 2>&1 &&
        c_ok "cores do tema atual aplicadas (e seguem os atalhos de tema/wallpaper)" ||
        c_warn "nao consegui ler as cores atuais; elas aparecem na proxima troca de wallpaper"
fi

# ---------------------------------------------------------------- Hyprland
HL="$CFG/hypr/hyprland.lua"
if [ -f "$HL" ]; then
    cp "$HERE/hypr/capshell.lua" "$CFG/hypr/capshell.lua"
    if ! grep -q 'require, "capshell"' "$HL"; then
        cp "$HL" "$HL.bak-capshell-$STAMP"
        printf '\n-- capshell (barra Quickshell). Para desligar, apague a linha abaixo.\npcall(require, "capshell")\n' >>"$HL"
        c_ok "hyprland.lua: linha do capshell adicionada (backup: $HL.bak-capshell-$STAMP)"
    else
        c_ok "hyprland.lua ja carrega o capshell"
    fi
else
    UP="$CFG/hypr/userprefs.conf"
    touch "$UP"
    if ! grep -q "capshell" "$UP"; then
        cp "$UP" "$UP.bak-capshell-$STAMP"
        cat >>"$UP" <<'EOF'

# capshell (barra Quickshell). Para desligar, apague este bloco.
exec-once = sleep 3 && ~/.local/bin/capshell autostart
layerrule = blur, ^(capshell-bar|capshell-popup)$
layerrule = ignorealpha 0, ^(capshell-bar|capshell-popup)$
layerrule = noanim, ^(capshell-popup)$
EOF
        c_ok "userprefs.conf: bloco do capshell adicionado (config antiga em hyprlang)"
    fi
fi

case ":$PATH:" in
*":$BIN:"*) ;;
*) c_warn "$BIN nao esta no PATH. O HyDE costuma incluir; se 'capshell' nao for achado, use o caminho completo." ;;
esac

echo
if [ "$NOW" -eq 0 ] && [ -t 0 ]; then
    read -rp "  Trocar a waybar pela capshell agora? [S/n] " r
    case "${r,,}" in n | nao | no) NOW=0 ;; *) NOW=1 ;; esac
fi
if [ "$NOW" -eq 1 ] && [ -n "${WAYLAND_DISPLAY:-}" ]; then
    "$BIN/capshell" use-capshell
    c_ok "pronto! Para voltar a waybar a qualquer momento: capshell use-waybar"
else
    c_info "quando quiser: capshell use-capshell   (ou faca logout/login)"
fi
echo
