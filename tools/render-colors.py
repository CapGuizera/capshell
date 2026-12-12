#!/usr/bin/env python3
"""Renders ~/.cache/hyde/wallbash/capshell.json once, without running HyDE scripts.

Reads the current colors from HyDE's cache (wall.dcol, plus the theme's theme.dcol when
wallbash is off) and applies the capshell.dcol template. After that HyDE itself
re-renders the file on every theme/wallpaper change.

Usage: render-colors.py <template.dcol>
"""
import os
import re
import sys

HOME = os.path.expanduser("~")
CACHE = os.environ.get("XDG_CACHE_HOME", HOME + "/.cache") + "/hyde"
STATE = os.environ.get("XDG_STATE_HOME", HOME + "/.local/state") + "/hyde/staterc"
CONF = os.environ.get("XDG_CONFIG_HOME", HOME + "/.config")


def parse(path):
    vals = {}
    try:
        for line in open(path):
            m = re.match(r'^(?:export\s+)?(\w+)="?([^"\n]*)"?', line.strip())
            if m:
                vals[m.group(1)] = m.group(2)
    except OSError:
        pass
    return vals


def main():
    tpl = open(sys.argv[1]).read().split("\n", 1)[1]
    state = parse(STATE)
    dcol = parse(CACHE + "/wall.dcol")
    mode_flag = int(state.get("enableWallDcol", "0") or 0)
    theme = state.get("HYDE_THEME", "")
    if mode_flag == 0 and theme:
        dcol.update(parse(f"{CONF}/hyde/themes/{theme}/theme.dcol"))
    if not dcol.get("dcol_pry1"):
        sys.exit("HyDE colors not found in " + CACHE + "/wall.dcol")

    mode = dcol.get("dcol_mode", "dark")
    invert = (mode_flag == 2 and mode == "light") or (mode_flag == 3 and mode == "dark")

    def idx(i):
        return 5 - i if invert else i

    out = tpl.replace("<wallbash_mode>", ("light" if mode == "dark" else "dark") if invert else mode)
    for i in range(1, 5):
        s = idx(i)
        out = out.replace(f"<wallbash_pry{i}>", dcol.get(f"dcol_pry{s}", ""))
        out = out.replace(f"<wallbash_txt{i}>", dcol.get(f"dcol_txt{s}", ""))
        for j in range(1, 10):
            out = out.replace(f"<wallbash_{i}xa{j}>", dcol.get(f"dcol_{s}xa{j}", ""))
    dest = CACHE + "/wallbash/capshell.json"
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, "w") as f:
        f.write(out)
    print("colors ->", dest)


if __name__ == "__main__":
    main()
