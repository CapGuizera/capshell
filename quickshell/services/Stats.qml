pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU, memoria, temperaturas, GPU, rede e disco (scripts/stats.py).
Singleton {
    id: root

    property var s: ({})
    // paineis que precisam de dados detalhados (GPU) se registram aqui
    property int detailUsers: 0

    readonly property real cpu: Config.demo ? 23 : (s.cpu ?? 0)
    readonly property var cpuTemp: Config.demo ? 54 : (s.cpu_temp ?? null)
    readonly property var gpuTemp: Config.demo ? 46 : (s.gpu_temp ?? null)
    readonly property var gpuUtil: Config.demo ? 7 : (s.gpu_util ?? null)
    readonly property string gpuName: Config.demo ? "GPU" : (s.gpu_name ?? "")
    readonly property real memUsed: Config.demo ? 6.1 * 1073741824 : (s.mem_used ?? 0)
    readonly property real memTotal: Config.demo ? 16 * 1073741824 : (s.mem_total ?? 1)
    readonly property real netRx: Config.demo ? 842000 : (s.net_rx ?? 0)
    readonly property real netTx: Config.demo ? 96000 : (s.net_tx ?? 0)
    readonly property real diskUsed: Config.demo ? 214e9 : (s.disk_used ?? 0)
    readonly property real diskTotal: Config.demo ? 512e9 : (s.disk_total ?? 1)
    readonly property int uptime: Config.demo ? 15720 : (s.uptime ?? 0)

    function gib(b) {
        return (b / 1073741824).toFixed(1) + " GiB";
    }
    function gb(b) {
        return Math.round(b / 1e9);
    }
    function rate(b) {
        if (b >= 1048576)
            return (b / 1048576).toFixed(1) + " MB/s";
        return Math.round(b / 1024) + " KB/s";
    }
    function uptimeText() {
        const h = Math.floor(uptime / 3600), m = Math.floor(uptime % 3600 / 60);
        const d = Math.floor(h / 24);
        const pt = Lang.code === "pt";
        const parts = [];
        if (d > 0)
            parts.push(d + (pt ? (d > 1 ? " dias" : " dia") : (d > 1 ? " days" : " day")));
        if (h % 24 > 0)
            parts.push((h % 24) + (pt ? (h % 24 > 1 ? " horas" : " hora") : (h % 24 > 1 ? " hours" : " hour")));
        parts.push(m + (pt ? (m === 1 ? " minuto" : " minutos") : (m === 1 ? " minute" : " minutes")));
        return parts.join(", ");
    }

    Process {
        id: proc
        running: !Config.demo
        command: ["python3", Config.scripts + "/stats.py"]
        stdinEnabled: true
        stdout: SplitParser {
            onRead: data => {
                try {
                    root.s = JSON.parse(data);
                } catch (e) {}
            }
        }
        onRunningChanged: if (!running && !Config.demo)
            restart.start()
        onStarted: write(root.detailUsers > 0 ? "detail 1\n" : "detail 0\n")
    }
    Timer {
        id: restart
        interval: 3000
        onTriggered: proc.running = true
    }
    onDetailUsersChanged: if (proc.running)
        proc.write(detailUsers > 0 ? "detail 1\n" : "detail 0\n")
}
