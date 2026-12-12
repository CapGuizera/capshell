#!/usr/bin/env python3
"""capshell - network state from NetworkManager (nmcli) + iproute2.

Prints JSON with: the primary connection, Wi-Fi (radio and networks), NetworkManager
VPN profiles, OpenVPN profiles (CapVPN list / config.json) and active tunnels that
NetworkManager does not manage (manual WireGuard, ZeroTier, Tailscale...). Those
tunnels are read-only: the bar never brings them up or down.
"""
import json
import os
import re
import subprocess

HOME = os.path.expanduser("~")
CONF = os.path.join(os.environ.get("XDG_CONFIG_HOME", HOME + "/.config"), "capshell", "config.json")

TUNNEL_RE = re.compile(r"^(tun|tap|wg|zt|tailscale|proton|nordlynx|mullvad|ppp|ipsec|utun)")


def sh(*args, timeout=6):
    try:
        return subprocess.run(args, capture_output=True, text=True, timeout=timeout).stdout
    except (OSError, subprocess.TimeoutExpired):
        return ""


def split_t(line):
    """Split a 'nmcli -t' line, honoring escaped '\\:'."""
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


def openvpn_profiles():
    """OpenVPN profiles: "vpn.openvpn" in config.json plus a CapVPN-style list file
    ("name|/path/file.ovpn" per line, default ~/.capvpn_list)."""
    try:
        with open(CONF) as f:
            vconf = json.load(f).get("vpn", {}) or {}
    except (OSError, ValueError):
        vconf = {}
    out, seen = [], set()
    for p in vconf.get("openvpn", []) or []:
        path = os.path.realpath(os.path.expanduser(p.get("config", "")))
        if path and path not in seen:
            seen.add(path)
            out.append({"name": p.get("name") or os.path.basename(path), "config": path})
    lst = os.path.expanduser(vconf.get("openvpnList") or "~/.capvpn_list")
    try:
        for line in open(lst):
            name, _, path = line.strip().partition("|")
            if not path:
                continue
            path = os.path.realpath(os.path.expanduser(path))
            if path not in seen:
                seen.add(path)
                out.append({"name": name or os.path.basename(path), "config": path})
    except OSError:
        pass
    return out


def running_openvpn():
    """Config files of the openvpn processes running right now (any user)."""
    configs = []
    for pid in os.listdir("/proc"):
        if not pid.isdigit():
            continue
        try:
            with open(f"/proc/{pid}/comm") as f:
                if f.read().strip() != "openvpn":
                    continue
            with open(f"/proc/{pid}/cmdline", "rb") as f:
                args = f.read().split(b"\0")
        except OSError:
            continue
        args = [a.decode(errors="ignore") for a in args]
        if any("nm-openvpn" in a for a in args):
            continue  # managed by NetworkManager, shown with the NM profiles
        cfg = ""
        for i, a in enumerate(args):
            if a == "--config" and i + 1 < len(args):
                cfg = args[i + 1]
            elif a.endswith(".ovpn") or a.endswith(".conf"):
                cfg = cfg or a
        configs.append((os.path.realpath(cfg) if cfg else "?", int(pid)))
    return configs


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

    # OpenVPN started outside NetworkManager (CapVPN, sudo openvpn ...)
    profiles = openvpn_profiles()
    procs = running_openvpn()
    running = {}
    for cfg, pid in procs:
        running.setdefault(cfg, []).append(pid)
    tun_ips = [ip for dev, ip in addrs.items() if dev.startswith("tun") and ip]
    tun_ip = tun_ips[0] if tun_ips else ""
    for p in profiles:
        p["active"] = p["config"] in running
        p["pids"] = running.get(p["config"], [])
        p["ip"] = tun_ip if p["active"] else ""
    known = {p["config"] for p in profiles}
    for cfg in running:
        if cfg not in known:
            profiles.append({"name": os.path.basename(cfg) if cfg != "?" else "OpenVPN",
                             "config": cfg, "active": True, "ip": tun_ip, "external": True,
                             "pids": running[cfg]})

    nm_devs = {v["dev"] for v in vpns if v["dev"]}
    tunnels = []
    try:
        for it in json.loads(sh("ip", "-j", "link") or "[]"):
            name = it.get("ifname", "")
            if running and name.startswith("tun"):
                continue  # already shown as the OpenVPN profile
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
        "openvpn": profiles,
        "openvpn_running": bool(running),
        "openvpn_connecting": bool(running) and not tun_ip,
        "tunnels": tunnels,
    }))


if __name__ == "__main__":
    main()
