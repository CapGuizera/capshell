pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Network and VPN: NetworkManager (scripts/net.py + nmcli monitor) and OpenVPN profiles.
Singleton {
    id: root

    property var n: Config.demo ? demoData : ({})
    readonly property var primary: n.primary ?? ({ type: "none" })
    readonly property bool wifiHw: n.wifi_hw ?? false
    readonly property bool wifiOn: n.wifi_on ?? false
    readonly property var networks: n.networks ?? []
    readonly property var vpns: n.vpns ?? []
    readonly property var tunnels: n.tunnels ?? []
    // OpenVPN outside NetworkManager: CapVPN list (~/.capvpn_list) + "vpn.openvpn" in config.json
    readonly property var openvpn: n.openvpn ?? []
    readonly property bool openvpnConnecting: n.openvpn_connecting ?? false
    readonly property var activeOvpn: openvpn.find(p => p.active) ?? null
    readonly property bool vpnActive: vpns.some(v => v.active) || tunnels.length > 0 || activeOvpn !== null
    // what the "Connected" card shows: a NetworkManager VPN or an OpenVPN profile
    readonly property var activeVpn: {
        const v = vpns.find(x => x.active);
        if (v)
            return v;
        const o = activeOvpn;
        return o ? { name: o.name, ip: o.ip, uuid: o.config, kind: "OpenVPN", openvpn: true } : null;
    }
    readonly property bool hasProfiles: vpns.length + openvpn.length > 0

    property string connecting: ""
    property string error: ""
    // when each VPN/tunnel was first seen active (for the timer)
    property var since: ({})

    readonly property string icon: {
        if (primary.type === "ethernet")
            return "ethernet-port";
        if (primary.type === "wifi") {
            const s = primary.signal ?? 0;
            return s > 66 ? "wifi" : s > 40 ? "wifi-high" : s > 20 ? "wifi-low" : "wifi-zero";
        }
        return wifiHw && !wifiOn ? "wifi-off" : "globe";
    }

    function signalIcon(s) {
        return s > 66 ? "wifi" : s > 40 ? "wifi-high" : s > 20 ? "wifi-low" : "wifi-zero";
    }

    function refresh() {
        if (!Config.demo && !proc.running)
            proc.running = true;
    }

    function nm(args, onDone) {
        const p = runner.createObject(root, { command: ["nmcli"].concat(args) });
        p.done.connect(function (code, err) {
            if (onDone)
                onDone(code, err);
            root.refresh();
            p.destroy();
        });
        p.running = true;
    }

    function setWifi(on) {
        nm(["radio", "wifi", on ? "on" : "off"]);
    }

    function connect(ssid, password) {
        if (Config.demo)
            return;
        error = "";
        connecting = ssid;
        const net = networks.find(x => x.ssid === ssid);
        let args;
        if (net && net.saved && !password)
            args = ["connection", "up", "id", ssid];
        else if (password)
            args = ["device", "wifi", "connect", ssid, "password", password];
        else
            args = ["device", "wifi", "connect", ssid];
        nm(args, function (code, err) {
            root.connecting = "";
            if (code !== 0)
                root.error = err.trim().split("\n").pop();
        });
    }

    function disconnectWifi() {
        if (primary.type === "wifi")
            nm(["device", "disconnect", primary.dev]);
    }

    function vpnUp(uuid) {
        if (Config.demo)
            return;
        connecting = uuid;
        error = "";
        nm(["connection", "up", "uuid", uuid], function (code, err) {
            root.connecting = "";
            if (code !== 0)
                root.error = err.trim().split("\n").pop();
        });
    }
    function vpnDown(uuid) {
        if (!Config.demo)
            nm(["connection", "down", "uuid", uuid]);
    }
    function vpnToggleAll(on) {
        if (on) {
            if (vpns.length)
                vpnUp(vpns[0].uuid);
            else if (openvpn.length)
                ovpnUp(openvpn[0].config);
        } else {
            for (const v of vpns)
                if (v.active)
                    vpnDown(v.uuid);
            if (activeOvpn)
                ovpnDown();
        }
    }

    // ---- OpenVPN (CapVPN profiles). Needs root: pkexec shows the polkit password dialog.
    // Only the openvpn processes of known profiles are stopped, never NetworkManager's.
    readonly property string ovpnLog: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/capshell-openvpn.log"
    readonly property string ovpnScript: 'for p in $3; do kill "$p" 2>/dev/null; done; '
        + 'for i in 1 2 3 4 5 6 7 8 9 10; do alive=; for p in $3; do kill -0 "$p" 2>/dev/null && alive=1; done; [ -z "$alive" ] && break; sleep 0.5; done; '
        + '[ -z "$1" ] && exit 0; '
        + 'openvpn --cd "$(dirname "$1")" --config "$1" --daemon --log "$2" --verb 3 || exit 3; '
        + 'chown "$4" "$2" 2>/dev/null; exit 0'
    property real ovpnStarted: 0

    function ovpnPids() {
        let out = [];
        for (const p of openvpn)
            out = out.concat(p.pids ?? []);
        return out.filter(x => /^[0-9]+$/.test(String(x))).join(" ");
    }
    function ovpnRun(config) {
        if (Config.demo)
            return;
        error = "";
        connecting = config || "__down";
        const p = runner.createObject(root, {
            command: ["pkexec", "/bin/sh", "-c", ovpnScript, "capshell-openvpn", config, ovpnLog, ovpnPids(), Quickshell.env("USER") || ""]
        });
        p.done.connect(function (code, err) {
            p.destroy();
            if (code === 126 || code === 127) {
                root.connecting = "";
                root.error = Lang.tr("Authentication cancelled");
            } else if (code !== 0) {
                root.connecting = "";
                root.error = Lang.tr("OpenVPN failed to start") + " · " + root.ovpnLog;
            } else if (config) {
                root.ovpnStarted = Date.now();
                ovpnPoll.start();
            } else {
                root.connecting = "";
            }
            root.refresh();
        });
        p.running = true;
    }
    function ovpnUp(config) {
        ovpnRun(config);
    }
    function ovpnDown() {
        ovpnRun("");
    }
    // the tunnel takes a few seconds to get its IP: poll until then (25s max, like CapVPN)
    Timer {
        id: ovpnPoll
        interval: 1500
        repeat: true
        onTriggered: {
            const p = root.openvpn.find(x => x.config === root.connecting);
            if (p && p.active && p.ip) {
                root.connecting = "";
                stop();
            } else if (Date.now() - root.ovpnStarted > 25000) {
                root.connecting = "";
                root.error = (p && p.active ? Lang.tr("Tunnel did not come up") : Lang.tr("OpenVPN exited")) + " · " + root.ovpnLog;
                stop();
            }
            root.refresh();
        }
    }

    function duration(key) {
        const t = since[key];
        if (!t)
            return "";
        const s = Math.floor((clock.now - t) / 1000);
        const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), ss = s % 60;
        const pad = x => (x < 10 ? "0" : "") + x;
        return pad(h) + ":" + pad(m) + ":" + pad(ss);
    }

    QtObject {
        id: clock
        property real now: Date.now()
    }
    Timer {
        interval: 1000
        repeat: true
        running: Popups.current === "vpn"
        onTriggered: clock.now = Date.now()
    }

    function updateSince() {
        const next = {};
        const now = Date.now();
        for (const v of vpns)
            if (v.active)
                next[v.uuid] = since[v.uuid] ?? now;
        for (const t of tunnels)
            next[t.name] = since[t.name] ?? now;
        for (const o of openvpn)
            if (o.active && o.ip)
                next[o.config] = since[o.config] ?? now;
        since = next;
        clock.now = now;
    }

    Component {
        id: runner
        Process {
            id: pr
            signal done(int code, string err)
            stderr: StdioCollector {
                id: errCol
            }
            onExited: (code, status) => Qt.callLater(() => pr.done(code, errCol.text))
        }
    }

    Process {
        id: proc
        command: ["python3", Config.scripts + "/net.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.n = JSON.parse(text);
                    root.updateSince();
                } catch (e) {}
            }
        }
    }

    // any NetworkManager event -> reload (debounced to merge bursts)
    Process {
        id: monitor
        running: !Config.demo
        // dies with the bar even if the bar is killed without cleanup
        command: ["setpriv", "--pdeathsig", "TERM", "nmcli", "monitor"]
        stdout: SplitParser {
            onRead: debounce.restart()
        }
        onRunningChanged: if (!running && !Config.demo)
            monitorRestart.start()
    }
    Timer {
        id: monitorRestart
        interval: 5000
        onTriggered: monitor.running = true
    }
    Timer {
        id: debounce
        interval: 700
        onTriggered: root.refresh()
    }
    Timer {
        interval: (Popups.current === "network" || Popups.current === "vpn" || Popups.current === "dashboard") ? 15000 : 60000
        repeat: true
        running: !Config.demo
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    Component.onCompleted: if (Config.demo)
        updateSince()

    readonly property var demoData: ({
            primary: { type: "wifi", name: "Home-5G", dev: "wlan0", ip: "192.168.1.24", signal: 82 },
            wifi_hw: true,
            wifi_on: true,
            networks: [{ ssid: "Home-5G", signal: 82, secure: true, active: true, saved: true }, { ssid: "Home-2.4G", signal: 70, secure: true, active: false, saved: true }, { ssid: "Studio", signal: 44, secure: true, active: false, saved: false }, { ssid: "Guest", signal: 18, secure: false, active: false, saved: false }],
            vpns: [{ name: "wg-home", uuid: "a", kind: "WireGuard", active: true, dev: "wg-home", ip: "10.8.0.2" }, { name: "Office", uuid: "b", kind: "OpenVPN", active: false, dev: "", ip: "" }, { name: "Frankfurt", uuid: "c", kind: "WireGuard", active: false, dev: "", ip: "" }],
            tunnels: [],
            openvpn: [{ name: "Lab (EU)", config: "/demo/lab-eu.ovpn", active: false, ip: "", pids: [] }, { name: "Lab (US)", config: "/demo/lab-us.ovpn", active: false, ip: "", pids: [] }]
        })
}
