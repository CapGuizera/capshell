#!/usr/bin/env python3
"""capshell - guarda as notificacoes de mensageiros (Discord, Telegram...).

Escuta as chamadas org.freedesktop.Notifications.Notify no barramento da sessao
com o dbus-monitor (so observa, nao substitui o swaync/dunst) e mantem as
ultimas mensagens em ~/.cache/capshell/messages.json para o popup da barra.

Uso: notifwatch.py [regex de apps]   (padrao: discord|vesktop|webcord|telegram|ayugram)
"""
import json
import os
import re
import subprocess
import sys
import time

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
    """Extrai app_name, summary e body dos argumentos de um Notify."""
    args, cur = [], None
    for ln in lines:
        if cur is not None:
            # string com quebra de linha: continua ate a linha que fecha com aspas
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
    proc = subprocess.Popen(
        ["dbus-monitor", "--session",
         "type='method_call',interface='org.freedesktop.Notifications',member='Notify'"],
        stdout=subprocess.PIPE, text=True, bufsize=1)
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
