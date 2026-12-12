#!/usr/bin/env python3
"""capshell - estado de rede via NetworkManager (nmcli) + iproute2.

Imprime um JSON com: conexao principal, Wi-Fi (radio e redes), perfis de VPN do
NetworkManager e tuneis ativos que nao sao do NetworkManager (OpenVPN de lab,
WireGuard manual, ZeroTier, Tailscale...). Tuneis de fora do NM sao so leitura:
a barra nunca derruba nem sobe esses.
"""
import json
import re
import subprocess

TUNNEL_RE = re.compile(r"^(tun|tap|wg|zt|tailscale|proton|nordlynx|mullvad|ppp|ipsec|utun)")


def sh(*args, timeout=6):
    try:
        return subprocess.run(args, capture_output=True, text=True, timeout=timeout).stdout
    except (OSError, subprocess.TimeoutExpired):
        return ""


def split_t(line):
    """Divide uma linha de 'nmcli -t' respeitando '\\:' escapado."""
    out, cur, esc = [], "", False
    for ch in line:
        if esc:
            cur += ch
            esc = False
        elif ch == "\\":
            esc = True
        elif ch == ":":
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    return out


def main():
    addrs = {}
    try:
        for it in json.loads(sh("ip", "-j", "-4", "addr") or "[]"):
            for a in it.get("addr_info", []):
                addrs.setdefault(it["ifname"], a.get("local"))
    except ValueError:
        pass

    devices = []
    for line in sh("nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device").splitlines():
        f = split_t(line)
        if len(f) >= 4:
            devices.append({"dev": f[0], "type": f[1], "state": f[2], "con": f[3]})

    wifi_hw = any(d["type"] == "wifi" for d in devices)
    radio = sh("nmcli", "radio", "wifi").strip() == "enabled"

    primary = {"type": "none", "name": "", "dev": "", "ip": "", "signal": 0, "speed": 0}
    for want in ("ethernet", "wifi"):
        for d in devices:
            if d["type"] == want and d["state"].startswith("connected") and "externally" not in d["state"]:
                if primary["type"] == "none":
                    primary = {"type": want, "name": d["con"], "dev": d["dev"],
                               "ip": addrs.get(d["dev"], ""), "signal": 0, "speed": 0}
    if primary["type"] == "ethernet":
        try:
            with open(f"/sys/class/net/{primary['dev']}/speed") as fh:
                primary["speed"] = int(fh.read().strip())
        except (OSError, ValueError):
            pass

    networks = {}
    if wifi_hw and radio:
        for line in sh("nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "device", "wifi",
                       "list", "--rescan", "no").splitlines():
            f = split_t(line)
            if len(f) < 4 or not f[1]:
                continue
            ssid, sig = f[1], int(f[2] or 0)
            cur = networks.get(ssid)
            if not cur or sig > cur["signal"] or f[0] == "*":
                networks[ssid] = {"ssid": ssid, "signal": sig, "secure": f[3] not in ("", "--"),
                                  "active": f[0] == "*" or (cur or {}).get("active", False)}
        for n in networks.values():
            if n["active"] and primary["type"] in ("none", "wifi"):
                primary.update(type="wifi", name=n["ssid"], signal=n["signal"])

    saved, vpns = set(), []
    for line in sh("nmcli", "-t", "-f", "NAME,UUID,TYPE,ACTIVE,DEVICE", "connection", "show").splitlines():
        f = split_t(line)
        if len(f) < 5:
            continue
        name, uuid, ctype, active, dev = f
        if ctype == "802-11-wireless":
            saved.add(name)
        elif ctype in ("vpn", "wireguard"):
            kind = "WireGuard"
            if ctype == "vpn":
                svc = sh("nmcli", "-g", "vpn.service-type", "connection", "show", uuid).strip()
                kind = svc.rsplit(".", 1)[-1].replace("openvpn", "OpenVPN").replace("openconnect", "OpenConnect") or "VPN"
            vpns.append({"name": name, "uuid": uuid, "kind": kind, "active": active == "yes",
                         "dev": dev, "ip": addrs.get(dev, "")})

    nm_devs = {v["dev"] for v in vpns if v["dev"]}
    tunnels = []
    try:
        for it in json.loads(sh("ip", "-j", "link") or "[]"):
            name = it.get("ifname", "")
            if TUNNEL_RE.match(name) and name not in nm_devs and "UP" in it.get("flags", []):
                tunnels.append({"name": name, "ip": addrs.get(name, "")})
    except ValueError:
        pass

    for n in networks.values():
        n["saved"] = n["ssid"] in saved
    print(json.dumps({
        "primary": primary,
        "wifi_hw": wifi_hw,
        "wifi_on": radio,
        "networks": sorted(networks.values(), key=lambda n: (not n["active"], -n["signal"]))[:12],
        "vpns": vpns,
        "tunnels": tunnels,
    }))


if __name__ == "__main__":
    main()
