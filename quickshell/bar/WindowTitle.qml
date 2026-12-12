import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import qs.services
import qs.components

// Janela em foco: classe em negrito + titulo.
Pill {
    id: root
    padding: 10
    spacing: 8

    readonly property var tl: ToplevelManager.activeToplevel
    readonly property bool has: Config.demo || (tl !== null && tl.activated)
    readonly property string appId: Config.demo ? "kitty" : (tl?.appId ?? "")
    readonly property string app: {
        const a = appId.split(".");
        return (a[a.length - 1] || "").toLowerCase();
    }
    readonly property string title: {
        if (Config.demo)
            return "~/.config/hypr";
        let t = tl?.title ?? "";
        t = t.replace(/^[^@\s]+@[^:\s]+:\s*/, "");          // "user@host: ~/dir" -> "~/dir"
        t = t.replace(/\s[—–-]\s(Mozilla Firefox|Google Chrome|Chromium|Brave|Vivaldi|Visual Studio Code|Code - OSS)$/i, "");
        return t === app ? "" : t;
    }
    readonly property string icon: {
        if (!has)
            return "panels-top-left";
        if (/kitty|alacritty|foot|wezterm|ghostty|konsole|terminal/i.test(appId))
            return "square-terminal";
        if (/firefox|chrom|brave|vivaldi|zen|librewolf|opera|edge/i.test(appId))
            return "globe";
        if (/code|codium|zed|nvim|neovide/i.test(appId))
            return "terminal";
        if (/discord|vesktop|telegram/i.test(appId))
            return "message-circle";
        if (/dolphin|thunar|nautilus|nemo|pcmanfm/i.test(appId))
            return "folder";
        return "app-window";
    }

    Icon {
        name: root.icon
        size: 14
        color: Theme.accent
    }
    Txt {
        text: root.has ? root.app : Lang.tr("Desktop")
        font.weight: Font.DemiBold
        Layout.maximumWidth: 140
    }
    Txt {
        visible: root.has && root.title !== ""
        text: root.title
        mono: true
        font.pixelSize: 11
        color: Theme.textDim
        Layout.maximumWidth: 260
    }
}
