#!/usr/bin/env python3
"""Gera quickshell/components/Icons.js a partir dos pacotes lucide-static e simple-icons.

Uso: gen-icons.py <dir lucide-static/package> <dir simple-icons/package> <saida Icons.js>

So e preciso rodar de novo para acrescentar icones; o Icons.js gerado vai no repo.
"""
import json
import re
import sys
from pathlib import Path

LUCIDE = """
pause play skip-back skip-forward shuffle repeat repeat-1 volume-2 volume-1 volume volume-x
mic mic-off headphones headset speaker monitor tv wifi wifi-low wifi-high wifi-zero wifi-off
ethernet-port network globe globe-lock shield-check shield house briefcase bluetooth
bluetooth-off bluetooth-connected keyboard gamepad-2 mouse smartphone settings power
layout-panel-left list-music gauge cloud-sun image cloud cloud-rain cloud-snow
cloud-lightning cloud-fog cloud-drizzle sun moon cloud-moon droplets wind sunset sunrise
eye cpu memory-stick hard-drive chevron-left chevron-right chevron-down chevron-up bell
bell-off plane coffee sun-medium lock clock user audio-lines palette wand-sparkles workflow
info sparkles refresh-cw thermometer arrow-down arrow-up check x terminal app-window
square-terminal folder music music-2 sun-moon blend layers panel-top rotate-ccw log-out
external-link lock-keyhole disc-3 snowflake cloud-sun-rain cloud-moon-rain usb plug
message-circle send circle-dot keyboard-music printer camera watch tablet-smartphone
cable link unlink search scan-eye dot circle loader-circle panels-top-left
""".split()

SIMPLE = {"archlinux": "arch", "discord": "discord", "telegram": "telegram",
          "youtubemusic": "youtubemusic", "spotify": "spotify", "firefoxbrowser": "firefox",
          "googlechrome": "chrome", "brave": "brave", "vlc": "vlc", "mpv": "mpv"}


def inner(svg: str) -> str:
    svg = re.sub(r"<!--.*?-->", "", svg, flags=re.S)
    svg = re.sub(r"<title>.*?</title>", "", svg, flags=re.S)
    m = re.search(r"<svg[^>]*>(.*)</svg>", svg, flags=re.S)
    body = m.group(1) if m else ""
    return re.sub(r"\s+", " ", body).replace("> <", "><").strip()


def main():
    lucide, simple, out = map(Path, sys.argv[1:4])
    icons = {}
    for name in LUCIDE:
        f = lucide / "icons" / f"{name}.svg"
        if not f.exists():
            print(f"[lucide] falta: {name}", file=sys.stderr)
            continue
        icons[name] = {"t": "s", "b": inner(f.read_text())}
    for slug, name in SIMPLE.items():
        f = simple / "icons" / f"{slug}.svg"
        if not f.exists():
            print(f"[simple-icons] falta: {slug}", file=sys.stderr)
            continue
        icons[name] = {"t": "f", "b": inner(f.read_text())}

    js = [
        ".pragma library",
        "// Gerado por tools/gen-icons.py. Nao editar a mao.",
        "// Icones de interface: Lucide (ISC, https://lucide.dev).",
        "// Logos de marca: Simple Icons (CC0, https://simpleicons.org).",
        "",
        "var data = " + json.dumps(icons, separators=(",", ":")) + ";",
        "",
        "function hex(c) {",
        "    var r = Math.round(c.r * 255), g = Math.round(c.g * 255), b = Math.round(c.b * 255);",
        "    return '#' + ((1 << 24) + (r << 16) + (g << 8) + b).toString(16).slice(1);",
        "}",
        "",
        "function has(name) { return data.hasOwnProperty(name); }",
        "",
        "function uri(name, color, stroke) {",
        "    var i = data[name] || data['circle'];",
        "    var col = hex(color);",
        "    var svg;",
        "    if (i.t === 'f')",
        "        svg = '<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" fill=\"' + col + '\">' + i.b + '</svg>';",
        "    else",
        "        svg = '<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"' + col",
        "            + '\" stroke-width=\"' + stroke + '\" stroke-linecap=\"round\" stroke-linejoin=\"round\">'",
        "            + i.b.replace(/currentColor/g, col) + '</svg>';",
        "    return 'data:image/svg+xml;utf8,' + encodeURIComponent(svg);",
        "}",
        "",
    ]
    out.write_text("\n".join(js))
    print(f"{len(icons)} icones -> {out}")


if __name__ == "__main__":
    main()
