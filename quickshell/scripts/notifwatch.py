#!/usr/bin/env python3
"""capshell - keeps messenger notifications (Discord, Telegram...).

Listens to org.freedesktop.Notifications.Notify calls on the session bus with
dbus-monitor (it only watches: swaync/dunst keep working) and keeps the latest
messages in ~/.cache/capshell/messages.json for the bar's popup.

Usage: notifwatch.py [app regex]   (default: discord|vesktop|webcord|telegram|ayugram)
"""
import json
import os
import re
import subprocess
import sys
import time
import ctypes
import signal


def die_with_parent():
    """Ask the kernel to SIGTERM this process when its parent (the bar) exits.
    This script only writes to a file, so it would never notice on its own."""
    try:
        ctypes.CDLL(None, use_errno=True).prctl(1, signal.SIGTERM)  # PR_SET_PDEATHSIG
    except (OSError, AttributeError):
        pass

HOME = os.path.expanduser("~")
CACHE_DIR = os.path.join(os.environ.get("XDG_CACHE_HOME", HOME + "/.cache"), "capshell")
OUT = os.path.join(CACHE_DIR, "messages.json")
KEEP = 40
APPS = re.compile(sys.argv[1] if len(sys.argv) > 1 else r"discord|vesktop|webcord|telegram|ayugram",
                  re.I)

STR_RE = re.compile(r'^\s{3}string "(.*)$')


def load():
    try:
        with open(OUT) as f:
            return json.load(f)
    except (OSError, ValueError):
        return []


def save(items):
    os.makedirs(CACHE_DIR, exist_ok=True)
    tmp = OUT + ".tmp"
    with open(tmp, "w") as f:
        json.dump(items[-KEEP:], f)
    os.replace(tmp, OUT)


def parse_call(lines):
    """Extract app_name, summary and body from a Notify call's arguments."""
    args, cur = [], None
    for ln in lines:
        if cur is not None:
            # multi-line string: keep reading until the line that closes the quote
            if ln.endswith('"') and not ln.endswith('\\"'):
                cur.append(ln[:-1])
                args.append("\n".join(cur))
                cur = None
            else:
                cur.append(ln)
            continue
        if ln.startswith("   array [") or ln.startswith("   int32"):
            if len(args) >= 4:
                break
            continue
        m = STR_RE.match(ln)
        if m:
            v = m.group(1)
            if v.endswith('"') and not v.endswith('\\"'):
                args.append(v[:-1])
            else:
                cur = [v]
        elif ln.startswith("   uint32"):
            args.append(None)  # replaces_id
    strs = [a for a in args if a is not None]
    if len(strs) < 4:
        return None
    app, _icon, summary, body = strs[:4]
    return app, summary, body


def main():
    items = load()
    die_with_parent()
    if os.getppid() == 1:
        return  # the bar is already gone
    proc = subprocess.Popen(
        ["dbus-monitor", "--session",
         "type='method_call',interface='org.freedesktop.Notifications',member='Notify'"],
        stdout=subprocess.PIPE, text=True, bufsize=1, preexec_fn=die_with_parent)
    signal.signal(signal.SIGTERM, lambda *_: (proc.terminate(), sys.exit(0)))
    block = None
    for raw in proc.stdout:
        ln = raw.rstrip("\n")
        if ln.startswith("method call") or ln.startswith("signal") or ln.startswith("method return"):
            if block:
                handle(block, items)
            block = [] if "member=Notify" in ln else None
            continue
        if block is not None:
            block.append(ln)
    if block:
        handle(block, items)


def handle(block, items):
    res = parse_call(block)
    if not res:
        return
    app, summary, body = res
    if not APPS.search(app or ""):
        return
    body = re.sub(r"<[^>]+>", "", body).strip()
    items.append({"app": app, "title": summary.strip(), "body": body[:300], "ts": int(time.time())})
    save(items)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
