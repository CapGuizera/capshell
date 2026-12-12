#!/usr/bin/env bash
# Choose a picture for the dashboard avatar.
# Usage: pick-avatar.sh [image]   (no argument = open a file chooser)
# The picture is cropped to a square (a bit above center, where faces usually are)
# and saved as ~/.config/capshell/avatar.png. ~/.face is never touched.
set -euo pipefail

dest="${XDG_CONFIG_HOME:-$HOME/.config}/capshell/avatar.png"
src="${1:-}"
start="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME")/"

if [[ -z "$src" ]]; then
    if command -v zenity >/dev/null; then
        src=$(zenity --file-selection --title="capshell: choose avatar" --filename="$start" \
            --file-filter="Images | *.png *.jpg *.jpeg *.webp *.gif *.bmp" 2>/dev/null) || exit 1
    elif command -v kdialog >/dev/null; then
        src=$(kdialog --title "capshell: choose avatar" --getopenfilename "$start" "image/png image/jpeg image/webp") || exit 1
    elif command -v yad >/dev/null; then
        src=$(yad --file --title="capshell: choose avatar" --filename="$start" \
            --file-filter="Images | *.png *.jpg *.jpeg *.webp" 2>/dev/null) || exit 1
    else
        echo "pick-avatar: install zenity, kdialog or yad (or pass the image path)" >&2
        exit 2
    fi
fi
[[ -f "$src" ]] || { echo "pick-avatar: not a file: $src" >&2; exit 1; }

mkdir -p "$(dirname "$dest")"
tmp="$dest.tmp.png"
if command -v magick >/dev/null; then
    read -r w h <<< "$(magick identify -format '%w %h' "$src[0]")"
    s=$(( w < h ? w : h ))
    x=$(( (w - s) / 2 ))
    y=$(( (h - s) / 10 ))     # tall pictures: keep the upper part (the face)
    magick "$src[0]" -auto-orient -crop "${s}x${s}+${x}+${y}" +repage -resize 512x512 "$tmp"
else
    cp -f "$src" "$tmp"       # the dashboard still crops it to a circle
fi
mv -f "$tmp" "$dest"
echo "$dest"
