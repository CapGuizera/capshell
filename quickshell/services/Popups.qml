pragma Singleton
import QtQuick
import Quickshell

// Which popup is open, on which monitor and where.
Singleton {
    id: root

    // "", "dashboard", "network", "vpn", "bluetooth", "sound", "messages", "hyde", "tray"
    property string current: ""
    property string tab: "overview"
    property string msgApp: "discord"
    property real anchorX: 0
    property var screen: null
    property var anchorItem: null   // the button that opened the current popup

    function open(name, item, scr, extra) {
        anchorItem = item ?? null;
        if (item) {
            const p = item.mapToItem(null, item.width / 2, 0);
            anchorX = p.x;
        }
        if (scr)
            screen = scr;
        if (name === "dashboard" && extra)
            tab = extra;
        if (name === "messages" && extra)
            msgApp = extra;
        current = name;
    }

    function toggle(name, item, scr, extra) {
        const same = current === name && (!scr || screen === scr) && (name !== "dashboard" || !extra || extra === tab) && (name !== "messages" || !extra || extra === msgApp);
        if (same)
            close();
        else
            open(name, item, scr, extra);
    }

    function close() {
        current = "";
    }

    // bar items each popup anchors to (used by IPC: "qs ipc call capshell toggle network")
    property var anchors: ({})
    function registerAnchor(scr, name, item) {
        const k = scr?.name ?? "";
        if (!anchors[k])
            anchors[k] = {};
        anchors[k][name] = item;
    }
    function toggleOn(scr, name, extra) {
        const a = anchors[scr?.name ?? ""] ?? {};
        const key = (name === "dashboard" && extra === "media") ? "media" : name;
        toggle(name, a[key] ?? a["dashboard"] ?? null, scr, extra);
    }
}
