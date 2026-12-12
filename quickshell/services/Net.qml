pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Rede e VPN via NetworkManager (scripts/net.py + nmcli monitor).
Singleton {
    id: root

    property var n: Config.demo ? demoData : ({})
    readonly property var primary: n.primary ?? ({ type: "none" })
    readonly property bool wifiHw: n.wifi_hw ?? false
    readonly property bool wifiOn: n.wifi_on ?? false
    readonly property var networks: n.networks ?? []
    readonly property var vpns: n.vpns ?? []
    readonly property var tunnels: n.tunnels ?? []
    readonly property bool vpnActive: vpns.some(v => v.active) || tunnels.length > 0
    readonly property var activeVpn: vpns.find(v => v.active) ?? null

    property string connecting: ""
    property string error: ""
    // quando cada VPN/tunel foi visto ativo pela primeira vez (para o cronometro)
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
        } else {
            for (const v of vpns)
                if (v.active)
                    vpnDown(v.uuid);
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

    // qualquer evento do NetworkManager -> relê (com atraso para juntar rajadas)
    Process {
        id: monitor
        running: !Config.demo
        command: ["nmcli", "monitor"]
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
            tunnels: []
        })
}
