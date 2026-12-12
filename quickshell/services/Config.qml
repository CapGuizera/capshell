pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Configuracao do usuario: ~/.config/capshell/config.json (opcional).
// Qualquer chave ausente usa o padrao abaixo. O arquivo e relido ao salvar.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/capshell"
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || home + "/.cache") + "/capshell"
    readonly property string hydeCache: (Quickshell.env("XDG_CACHE_HOME") || home + "/.cache") + "/hyde"
    readonly property string scripts: Quickshell.shellDir + "/scripts"
    readonly property bool demo: Quickshell.env("CAPSHELL_DEMO") === "1"
    // so para gerar screenshots: restringe a barra a um monitor
    readonly property string onlyScreen: Quickshell.env("CAPSHELL_SCREEN") || ""

    property var user: ({})

    readonly property var defaults: ({
            language: "auto",          // "auto", "en" ou "pt"
            workspaces: 5,             // quantas workspaces sempre aparecem
            clock24h: true,
            showSeconds: false,
            avatar: "",                // vazio = ~/.face se existir
            tray: true,                // icones da bandeja (nm-applet, Discord...) atras da setinha
            weather: { city: "", latitude: null, longitude: null, units: "metric" },
            messengers: {
                capture: true,         // guarda as notificacoes do Discord/Telegram para o popup
                discord: "discord",    // comando para abrir o Discord
                telegram: "Telegram"   // comando para abrir o Telegram (some se nao existir)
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
                console.warn("capshell: config.json invalido:", e);
            }
        }
        onLoadFailed: root.user = {}
    }
}
