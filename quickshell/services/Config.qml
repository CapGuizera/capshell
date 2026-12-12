pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// User configuration: ~/.config/capshell/config.json (optional).
// Any missing key uses the default below. The file is reloaded when saved.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/capshell"
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || home + "/.cache") + "/capshell"
    readonly property string hydeCache: (Quickshell.env("XDG_CACHE_HOME") || home + "/.cache") + "/hyde"
    readonly property string scripts: Quickshell.shellDir + "/scripts"
    readonly property bool demo: Quickshell.env("CAPSHELL_DEMO") === "1"
    // screenshots only: restrict the bar to one output
    readonly property string onlyScreen: Quickshell.env("CAPSHELL_SCREEN") || ""

    property var user: ({})

    readonly property var defaults: ({
            language: "auto",          // "auto", "en" or "pt"
            workspaces: 5,             // how many workspaces are always shown
            clock24h: true,
            showSeconds: false,
            avatar: "",                // empty = ~/.config/capshell/avatar.png, then ~/.face
            tray: true,                // tray icons (nm-applet, Discord...) behind the chevron
            excludeScreens: [],        // output names that never get a bar, e.g. ["HEADLESS-2"]
            weather: { city: "", latitude: null, longitude: null, units: "metric" },
            messengers: {
                capture: true,         // keep Discord/Telegram notifications for the popup
                discord: "discord",    // command that opens Discord
                telegram: "Telegram"   // command that opens Telegram (hidden if not installed)
            },
            vpn: {
                openvpnList: "~/.capvpn_list", // "name|/path/file.ovpn" per line (CapVPN format)
                openvpn: [],                   // or list them here: [{ "name": "Lab", "config": "~/vpn/lab.ovpn" }]
                auth: "sudo"                   // "sudo" (password typed in the popup) or "polkit" (system dialog)
            },
            media: {
                hdCovers: true,        // YouTube / YouTube Music: use the HD thumbnail as cover
                // sites whose audio (voice messages) must not replace the song shown in the bar
                ignore: ["web.whatsapp.com", "web.telegram.org", "discord.com"]
            },
            commands: {
                launcher: "hyde-shell rofilaunch",
                power: "hyde-shell logoutlaunch 2",
                powerAlt: "hyde-shell logoutlaunch 1",
                networkSettings: "nm-connection-editor",
                bluetoothSettings: "blueman-manager",
                soundSettings: "pavucontrol",
                systemMonitor: "hyde-shell system.monitor",
                terminal: "kitty"
            }
        })

    function get(path) {
        const keys = path.split(".");
        let u = user, d = defaults;
        for (const k of keys) {
            u = (u !== undefined && u !== null) ? u[k] : undefined;
            d = (d !== undefined && d !== null) ? d[k] : undefined;
        }
        return (u === undefined || u === null || u === "") ? d : u;
    }

    readonly property int workspaces: get("workspaces")
    readonly property bool clock24h: get("clock24h")
    readonly property bool showSeconds: get("showSeconds")
    readonly property bool tray: get("tray")

    function run(cmd) {
        if (!cmd)
            return;
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    FileView {
        path: root.configDir + "/config.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.user = JSON.parse(text());
            } catch (e) {
                console.warn("capshell: invalid config.json:", e);
            }
        }
        onLoadFailed: root.user = {}
    }
}
