pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Recent Discord/Telegram notifications (captured by scripts/notifwatch.py,
// without replacing the notification daemon) + app state.
Singleton {
    id: root

    property var items: Config.demo ? demoItems : []
    property var seen: ({})
    property bool discordRunning: Config.demo
    property bool telegramInstalled: Config.demo
    property bool telegramRunning: false
    property string telegramCmd: ""

    function appKey(app) {
        const a = (app || "").toLowerCase();
        return (a.indexOf("telegram") >= 0 || a.indexOf("ayugram") >= 0) ? "telegram" : "discord";
    }
    function list(key) {
        return items.filter(m => appKey(m.app) === key).slice().reverse();
    }
    function unread(key) {
        const t = seen[key] ?? 0;
        return items.filter(m => appKey(m.app) === key && m.ts > t).length;
    }
    readonly property int discordUnread: { items; seen; return unread("discord"); }
    readonly property int telegramUnread: { items; seen; return unread("telegram"); }

    function markSeen(key) {
        if (Config.demo)
            return;
        const s = Object.assign({}, seen);
        s[key] = Math.floor(Date.now() / 1000);
        seen = s;
        seenFile.setText(JSON.stringify(s));
    }

    function clear(key) {
        if (Config.demo)
            return;
        items = items.filter(m => appKey(m.app) !== key);
        msgFile.setText(JSON.stringify(items));
    }

    function ago(ts) {
        const s = Math.max(0, Math.floor(Date.now() / 1000) - ts);
        if (s < 60)
            return Lang.code === "pt" ? "agora" : "now";
        if (s < 3600)
            return Math.floor(s / 60) + "m";
        if (s < 86400)
            return Math.floor(s / 3600) + "h";
        return Math.floor(s / 86400) + "d";
    }

    function hasWindow(re) {
        return ToplevelManager.toplevels.values.some(t => re.test(t.appId || ""));
    }

    function raise(re) {
        const t = ToplevelManager.toplevels.values.find(w => re.test(w.appId || ""));
        if (t)
            t.activate();
        return !!t;
    }

    function openDiscord() {
        Popups.close();
        if (raise(/^(discord|vesktop|webcord)$/i))
            return;
        if (hasWindow(/^(discord|vesktop|webcord)$/i))
            Hypr.focusClass("^(discord|vesktop|WebCord)$");
        else
            Config.run(Config.get("messengers.discord"));
    }
    function openTelegram() {
        Popups.close();
        if (raise(/telegram|ayugram/i))
            return;
        if (hasWindow(/telegram|ayugram/i))
            Hypr.focusClass("^(org.telegram.desktop|telegram-desktop|.*[Aa]yu[Gg]ram.*)$");
        else
            Config.run(telegramCmd || Config.get("messengers.telegram"));
    }

    // ---- notification capture
    Process {
        id: watcher
        running: !Config.demo && Config.get("messengers.capture")
        command: ["python3", Config.scripts + "/notifwatch.py"]
        onRunningChanged: if (!running && !Config.demo && Config.get("messengers.capture"))
            watcherRestart.start()
    }
    Timer {
        id: watcherRestart
        interval: 5000
        onTriggered: watcher.running = true
    }

    FileView {
        id: msgFile
        path: Config.cacheDir + "/messages.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            if (Config.demo)
                return;
            try {
                root.items = JSON.parse(text());
            } catch (e) {}
        }
    }
    FileView {
        id: seenFile
        path: Config.cacheDir + "/seen.json"
        printErrors: false
        onLoaded: {
            try {
                root.seen = JSON.parse(text());
            } catch (e) {}
        }
    }

    // ---- open/installed apps
    Process {
        id: check
        command: ["sh", "-c", "pgrep -u \"$USER\" -ix 'discord|vesktop|webcord|electron.*discord' >/dev/null && echo D; pgrep -u \"$USER\" -if 'telegram|ayugram' >/dev/null && echo T; for c in \"$1\" Telegram telegram-desktop ayugram-desktop; do command -v \"$c\" >/dev/null 2>&1 && { echo \"C $c\"; break; }; done", "sh", Config.get("messengers.telegram")]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                root.discordRunning = lines.indexOf("D") >= 0;
                root.telegramRunning = lines.indexOf("T") >= 0;
                const c = lines.find(l => l.startsWith("C "));
                root.telegramInstalled = !!c;
                root.telegramCmd = c ? c.slice(2) : "";
            }
        }
    }
    Timer {
        interval: 10000
        repeat: true
        running: !Config.demo
        triggeredOnStart: true
        onTriggered: check.running = true
    }

    readonly property var demoItems: [
        { app: "discord", title: "#hyprland", body: "new release is out, changelog pinned", ts: Math.floor(Date.now() / 1000) - 3700 },
        { app: "discord", title: "mira", body: "that bar looks really clean", ts: Math.floor(Date.now() / 1000) - 1080 },
        { app: "discord", title: "alex", body: "push the dotfiles when you can", ts: Math.floor(Date.now() / 1000) - 120 }
    ]
    readonly property int demoUnread: 2
}
