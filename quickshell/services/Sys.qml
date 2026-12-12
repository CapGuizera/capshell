pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Quick settings: night light (HyDE's hyprsunset), do not disturb (swaync or
// dunst), airplane mode (rfkill), caffeine and brightness (backlight or hyprsunset gamma).
Singleton {
    id: root

    readonly property string sunsetState: (Quickshell.env("XDG_STATE_HOME") || Config.home + "/.local/state") + "/hyde/hyprsunset"
    property int sunTemp: 6500
    property int sunGamma: 100
    property bool sunEnabled: true
    readonly property bool nightLight: Config.demo ? false : (sunEnabled && sunTemp < 6000)

    property bool dnd: false
    property string notifDaemon: ""   // "swaync" | "dunst" | ""
    property bool airplane: false
    property bool caffeine: Config.demo

    property bool hasBacklight: false
    property real backlight: 0.58
    readonly property real brightness: Config.demo ? 0.58 : (hasBacklight ? backlight : sunGamma / 100)

    function toggleNightLight() {
        if (nightLight)
            Config.run("hyde-shell hyprsunset --cm temp -s identity -q");
        else
            Config.run((sunEnabled ? "" : "hyde-shell hyprsunset -t -q; ") + "hyde-shell hyprsunset --cm temp -s 4000 -q");
    }

    function setBrightness(v) {
        v = Math.max(0.2, Math.min(1, v));
        if (hasBacklight) {
            backlight = v;
            pendingCmd = "brightnessctl -q set " + Math.round(v * 100) + "%";
        } else {
            sunGamma = Math.round(v * 100);
            pendingCmd = "hyde-shell hyprsunset --cm gamma -s " + Math.round(v * 100) + " -q";
        }
        apply.restart();
    }
    property string pendingCmd: ""
    Timer {
        id: apply
        interval: 120
        onTriggered: Config.run(root.pendingCmd)
    }

    function toggleDnd() {
        if (notifDaemon === "swaync")
            Config.run("swaync-client -d -sw");
        else if (notifDaemon === "dunst")
            Config.run("dunstctl set-paused toggle");
        dnd = !dnd;
        pollLater.restart();
    }
    function toggleAirplane() {
        Config.run(airplane ? "rfkill unblock all" : "rfkill block all");
        airplane = !airplane;
        pollLater.restart();
    }

    FileView {
        path: root.sunsetState
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const f = text().trim().split("|");
            root.sunTemp = parseInt(f[0]) || 6500;
            root.sunGamma = parseInt(f[1]) || 100;
            root.sunEnabled = (f[2] ?? "1") === "1";
        }
    }

    Process {
        id: poll
        command: ["sh", "-c", "if pgrep -x swaync >/dev/null; then echo daemon=swaync; echo dnd=$(swaync-client -D 2>/dev/null); elif pgrep -x dunst >/dev/null; then echo daemon=dunst; echo dnd=$(dunstctl is-paused 2>/dev/null); fi; " + "n=$(rfkill -n -o SOFT 2>/dev/null | wc -l); b=$(rfkill -n -o SOFT 2>/dev/null | grep -c '^blocked'); [ \"$n\" -gt 0 ] && [ \"$n\" = \"$b\" ] && echo air=1 || echo air=0; " + "d=$(ls /sys/class/backlight 2>/dev/null | head -1); if [ -n \"$d\" ]; then echo bl=$(( $(cat /sys/class/backlight/$d/brightness) * 100 / $(cat /sys/class/backlight/$d/max_brightness) )); fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const l of text.split("\n")) {
                    const [k, v] = l.split("=");
                    if (k === "daemon")
                        root.notifDaemon = v;
                    else if (k === "dnd")
                        root.dnd = v === "true";
                    else if (k === "air")
                        root.airplane = v === "1";
                    else if (k === "bl") {
                        root.hasBacklight = true;
                        if (!apply.running)
                            root.backlight = parseInt(v) / 100;
                    }
                }
            }
        }
    }
    Timer {
        interval: Popups.current === "dashboard" ? 4000 : 30000
        repeat: true
        running: !Config.demo
        triggeredOnStart: true
        onTriggered: poll.running = true
    }
    Timer {
        id: pollLater
        interval: 900
        onTriggered: poll.running = true
    }
}
