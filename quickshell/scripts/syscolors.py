#!/usr/bin/env python3
"""Apply the capshell colors to the whole HyDE system: terminal, GTK and Qt apps,
rofi, Hyprland borders and everything else HyDE paints from the wallpaper.

HyDE keeps the wallpaper palette in ~/.cache/hyde/dcols/<sha1>.dcol and renders every
app template from it (color.set.sh). With a custom accent, this script rewrites that
palette with the chosen hue (keeping the light/dark steps of the original) and asks
HyDE to render again. The original palette is kept, and "wallpaper" puts it back.

Safe to run any number of times: it does nothing when the palette is already right.
Usage: syscolors.py [colors.json]
"""
import colorsys
import fcntl
import hashlib
import json
import os
import re
import subprocess
import sys

HOME = os.path.expanduser("~")
CACHE = os.environ.get("XDG_CACHE_HOME") or os.path.join(HOME, ".cache")
HYDE = os.path.join(CACHE, "hyde")
WALL = os.path.join(HYDE, "wall.set")
DCOLS = os.path.join(HYDE, "dcols")
STATE_DIR = os.path.join(CACHE, "capshell", "syscolors")
ORIG_DIR = os.path.join(STATE_DIR, "orig")
STATE = os.path.join(STATE_DIR, "state.json")
COLOR_SET = os.path.join(HOME, ".local", "lib", "hyde", "color.set.sh")
CONFIG = os.environ.get("XDG_CONFIG_HOME") or os.path.join(HOME, ".config")
COLORS = sys.argv[1] if len(sys.argv) > 1 else os.path.join(CONFIG, "capshell", "colors.json")

LINE = re.compile(r'^(dcol_[A-Za-z0-9]+)="([0-9A-Fa-f]{6})"$')


def sha1(data):
    return hashlib.sha1(data).hexdigest()


def read(path):
    with open(path, "rb") as f:
        return f.read()


def write(path, data):
    tmp = path + ".capshell-tmp"
    with open(tmp, "wb") as f:
        f.write(data)
    os.replace(tmp, path)


def choice():
    try:
        c = json.load(open(COLORS))
    except (OSError, ValueError):
        c = {}
    accent = c.get("accent", "wallpaper")
    if not re.fullmatch(r"#[0-9a-fA-F]{6}", str(accent)):
        accent = "wallpaper"
    background = c.get("background") if c.get("background") in ("tinted", "black") else "wallpaper"
    return accent.lower(), background, c.get("system", True) is not False


def terminal_choice():
    try:
        c = json.load(open(COLORS))
    except (OSError, ValueError):
        c = {}
    return "dark" if c.get("terminal") == "dark" else "auto"


KITTY_DIR = os.path.join(CONFIG, "kitty")
KITTY_CONF = os.path.join(KITTY_DIR, "capshell.conf")


def bar_base(accent, background):
    """The bar's background color (same math as Theme.qml), or None for the wallpaper one."""
    if background == "black":
        return "09090b"
    if background == "tinted":
        a = accent if accent != "wallpaper" else "#6aa8f7"
        b, t = (0x07, 0x09, 0x0E), 0.07
        rgb = [round(b[i] * (1 - t) + int(a[1 + 2 * i:3 + 2 * i], 16) * t) for i in range(3)]
        return "%02x%02x%02x" % tuple(rgb)
    return None


def wall_pry1():
    """HyDE's terminal background for the current wallpaper (dcol_pry1), or None."""
    try:
        h = sha1(read(os.path.realpath(WALL)))
        m = re.search(r'^dcol_pry1="([0-9A-Fa-f]{6})"', open(os.path.join(DCOLS, h + ".dcol")).read(), re.M)
        return m.group(1).lower() if m else None
    except OSError:
        return None


def apply_terminal():
    """Terminal background: "auto" follows the bar (wallpaper background: HyDE colors and
    translucent window; black/tinted: the bar's color, opaque); "dark" is the same, only
    a little darker. Writes ~/.config/kitty/capshell.conf
    (included last by kitty.conf) and the Hyprland opacity rule reads colors.json."""
    if not os.path.isdir(KITTY_DIR):
        return
    accent, background, _ = choice()
    mode = terminal_choice()
    base = bar_base(accent, background)
    opaque = base is not None
    if mode == "dark":
        src = base or wall_pry1()
        if src:
            # a little darker than the automatic background (35% towards black)
            base = "%02x%02x%02x" % tuple(round(int(src[i:i + 2], 16) * 0.65) for i in (0, 2, 4))
    body = "# Written by capshell (bar colors > Terminal). Do not edit.\n"
    if base:
        body += "background #%s\n" % base
    kconf = os.path.join(KITTY_DIR, "kitty.conf")
    try:
        k = open(kconf).read()
        if "include capshell.conf" not in k:
            with open(kconf, "a") as f:
                f.write("\n# --- terminal background from the capshell bar (capshell) ---\ninclude capshell.conf\n")
    except OSError:
        pass
    old = open(KITTY_CONF).read() if os.path.exists(KITTY_CONF) else None
    mark = os.path.join(STATE_DIR, "terminal")
    old_mode = open(mark).read().strip() if os.path.exists(mark) else "translucent"
    mode = "opaque" if opaque else "translucent"
    if old != body:
        write(KITTY_CONF, body.encode())
        subprocess.call(["pkill", "-USR1", "-x", "kitty"], stderr=subprocess.DEVNULL)
    if old_mode != mode:
        os.makedirs(STATE_DIR, exist_ok=True)
        write(mark, mode.encode())
        # capshell.lua reads colors.json for the opacity rule
        subprocess.call(["hyprctl", "reload"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def hls(hexs):
    r, g, b = (int(hexs[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return colorsys.rgb_to_hls(r, g, b)


def to_hex(h, l, s):
    r, g, b = colorsys.hls_to_rgb(h, max(0.0, min(1.0, l)), max(0.0, min(1.0, s)))
    return "%02X%02X%02X" % (round(r * 255), round(g * 255), round(b * 255))


def recolor(text, accent, background):
    ah = al = as_ = None
    if accent != "wallpaper":
        ah, al, as_ = hls(accent[1:])
    out, new = [], {}
    for line in text.decode().split("\n"):
        m = LINE.match(line)
        if m:
            key, val = m.group(1), m.group(2)
            h, l, s = hls(val)
            if ah is not None and re.fullmatch(r"dcol_[1-4]xa[1-9]", key):
                # accent shades: the chosen hue, the original lightness steps
                val = to_hex(ah, l, s + (as_ - s) * 0.55)
            elif background != "wallpaper" and re.fullmatch(r"dcol_pry[1-4]", key):
                hue = ah if ah is not None else h
                if background == "tinted":
                    val = to_hex(hue, l, min(0.35, max(s, 0.18)) if ah is not None else s)
                else:  # black
                    val = to_hex(hue, l * 0.45, s * 0.3)
            if ah is not None and (key == "dcol_pry4" or re.fullmatch(r"dcol_[1-4]xa8", key)):
                # the exact chosen color where HyDE puts its main accent: the terminal
                # cursor (pry4) and the selection/highlight shade of the apps (xa8)
                val = accent[1:].upper()
            new[key] = val
            line = '%s="%s"' % (key, val)
        else:
            m = re.match(r'^(dcol_[A-Za-z0-9]+)_rgba="rgba\(\d+,\d+,\d+,\\1\)"$', line)
            if m and m.group(1) in new:
                v = new[m.group(1)]
                line = '%s_rgba="rgba(%d,%d,%d,\\1)"' % (m.group(1), int(v[0:2], 16), int(v[2:4], 16), int(v[4:6], 16))
        out.append(line)
    return "\n".join(out).encode()


def main():
    os.makedirs(STATE_DIR, exist_ok=True)
    apply_terminal()
    if not os.path.exists(COLOR_SET):
        return 0  # not HyDE
    wall = os.path.realpath(WALL)
    if not os.path.isfile(wall):
        return 0
    h = sha1(read(wall))
    dcol = os.path.join(DCOLS, h + ".dcol")
    if not os.path.isfile(dcol):
        return 0  # HyDE is still building it
    os.makedirs(ORIG_DIR, exist_ok=True)
    with open(os.path.join(STATE_DIR, "lock"), "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            state = json.load(open(STATE))
        except (OSError, ValueError):
            state = {}
        accent, background, system = choice()
        cur = read(dcol)
        entry = state.get(h)
        ours = bool(entry) and entry.get("sig") == sha1(cur)
        orig_path = os.path.join(ORIG_DIR, h + ".dcol")
        if not ours:
            write(orig_path, cur)  # HyDE's own palette for this wallpaper
        orig = read(orig_path) if os.path.exists(orig_path) else cur
        custom = system and (accent != "wallpaper" or background != "wallpaper")
        if custom:
            if ours and entry.get("accent") == accent and entry.get("background") == background:
                return 0
            new = recolor(orig, accent, background)
            state[h] = {"sig": sha1(new), "accent": accent, "background": background}
        else:
            if not ours:
                return 0
            new = orig
            state.pop(h, None)
        write(dcol, new)
        write(STATE, json.dumps(state, indent=1).encode())
    # let HyDE paint every app with the palette (same call a wallpaper change makes)
    subprocess.Popen([COLOR_SET, wall], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                     stderr=subprocess.DEVNULL, start_new_session=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
