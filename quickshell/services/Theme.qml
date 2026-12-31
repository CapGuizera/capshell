pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colors and fonts.
// "Wallpaper" colors come from HyDE's wallbash: the template ~/.config/hyde/wallbash/always/capshell.dcol
// renders ~/.cache/hyde/wallbash/capshell.json on every theme/wallpaper change, and that file is watched.
// The user can override the accent and the background in ~/.config/capshell/colors.json
// (written by the color picker in the HyDE menu and in Settings).
Singleton {
    id: root

    property var pal: ({})
    property var custom: ({})

    // ---- user choice: accent "wallpaper" or "#rrggbb"; background "wallpaper", "tinted" or "black"
    readonly property string accentChoice: /^#[0-9a-fA-F]{6}$/.test(custom.accent ?? "") ? custom.accent.toLowerCase() : "wallpaper"
    readonly property string backgroundChoice: ["tinted", "black"].indexOf(custom.background) >= 0 ? custom.background : "wallpaper"

    readonly property var presets: [
        { name: "Blue", color: "#6aa8f7" }, { name: "Cyan", color: "#5cd0e6" }, { name: "Teal", color: "#4fd1b0" },
        { name: "Green", color: "#7ddc8c" }, { name: "Lime", color: "#b9e06b" }, { name: "Amber", color: "#f2c45e" },
        { name: "Orange", color: "#f59a5b" }, { name: "Red", color: "#f2737a" }, { name: "Pink", color: "#f28cc6" },
        { name: "Magenta", color: "#e07bf2" }, { name: "Purple", color: "#a98cf7" }, { name: "Silver", color: "#c9d1dc" }
    ]

    // also paint the terminal, GTK/Qt apps, rofi and window borders (HyDE) with these colors
    readonly property bool systemWide: custom.system !== false
    // terminal background: "auto" (HyDE, wallpaper colors, translucent) or "bar" (same as the bar, opaque)
    readonly property string terminalChoice: custom.terminal === "bar" ? "bar" : "auto"

    function setColors(accent, background, system, terminal) {
        const next = {
            accent: accent === undefined ? accentChoice : accent,
            background: background === undefined ? backgroundChoice : background,
            system: system === undefined ? systemWide : system,
            terminal: terminal === undefined ? terminalChoice : terminal
        };
        custom = next;
        colorsFile.setText(JSON.stringify(next, null, 4) + "\n");
        syncSystem.restart();
    }

    // syscolors.py rewrites HyDE's wallpaper palette with the chosen colors (or puts the
    // original back) and asks HyDE to repaint. It does nothing when everything is already
    // right, so it also runs after every wallpaper change (the palette file changes).
    Timer {
        id: syncSystem
        interval: 900
        onTriggered: {
            if (Config.demo || Quickshell.env("CAPSHELL_COLORS"))
                return;
            Quickshell.execDetached(["python3", Config.scripts + "/syscolors.py", colorsFile.path]);
        }
    }

    readonly property bool wallDark: (pal.mode ?? "dark") !== "light"
    readonly property bool dark: backgroundChoice !== "wallpaper" || wallDark

    // ---- base palette
    readonly property color wallAccent: pickAccent()
    readonly property color accent: accentChoice !== "wallpaper" ? accentChoice : wallAccent
    readonly property color base: backgroundChoice === "tinted" ? mix(Qt.color("#07090e"), accent, 0.07)
        : backgroundChoice === "black" ? "#09090b" : (pal.pry1 ?? "#0b0d17")
    readonly property color base2: backgroundChoice === "wallpaper" ? (pal.pry2 ?? "#141827") : mix(base, text, 0.06)
    readonly property color text: backgroundChoice === "tinted" ? mix(Qt.color("#e9edf5"), accent, 0.08)
        : backgroundChoice === "black" ? "#e6e8ec" : (pal.txt1 ?? "#dfe5f5")

    function pickAccent() {
        // accent color: a light, saturated tone from the theme itself
        const c = [pal.a1_8, pal.a3_8, pal.a2_8, pal.a4_8, pal.a1_7].filter(x => !!x);
        if (!c.length)
            return "#8fb2ff";
        let best = c[0], score = -1;
        for (const h of c) {
            const q = Qt.color(h);
            const s = q.hsvSaturation * (wallDark ? q.hsvValue : 1 - q.hsvValue * 0.5);
            if (s > score + 0.08) {
                best = h;
                score = s;
            }
        }
        return best;
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
    function mix(a, b, t) {
        return Qt.rgba(a.r * (1 - t) + b.r * t, a.g * (1 - t) + b.g * t, a.b * (1 - t) + b.b * t, a.a * (1 - t) + b.a * t);
    }

    // ---- surfaces (all translucent: Hyprland blurs what is behind)
    readonly property color pill: alpha(mix(base, text, 0.03), 0.78)
    readonly property color pillBorder: alpha(text, 0.07)
    readonly property color panel: alpha(mix(base, text, 0.035), 0.86)
    readonly property color panelBorder: alpha(text, 0.08)
    readonly property color card: alpha(text, 0.035)
    readonly property color cardBorder: alpha(text, 0.06)
    readonly property color hover: alpha(text, 0.06)
    readonly property color selected: alpha(accent, 0.15)
    readonly property color track: alpha(text, 0.09)

    // ---- text
    readonly property color textDim: alpha(text, 0.62)
    readonly property color textFaint: alpha(text, 0.36)
    readonly property color onAccent: dark ? mix(base, "#000000", 0.2) : "#ffffff"

    // ---- fixed status colors
    readonly property color good: "#7ddc9a"
    readonly property color warn: "#f2c86b"
    readonly property color bad: "#f2777a"

    // ---- fonts
    readonly property string sans: pickFont(["Inter Variable", "Inter", "Cantarell", "Noto Sans", "sans-serif"])
    readonly property string mono: pickFont(["JetBrains Mono", "JetBrainsMono Nerd Font", "CaskaydiaCove Nerd Font Mono", "monospace"])

    function pickFont(list) {
        const fams = Qt.fontFamilies();
        for (const f of list)
            if (fams.indexOf(f) >= 0)
                return f;
        return list[list.length - 1];
    }

    // ---- sizes
    readonly property int barHeight: 34
    readonly property int barMargin: 8
    readonly property int radius: 10
    readonly property int radiusLg: 16
    readonly property int fontSize: 12

    FileView {
        id: file
        path: Quickshell.env("CAPSHELL_PALETTE") || (Config.hydeCache + "/wallbash/capshell.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.pal = JSON.parse(text());
            } catch (e) {
                console.warn("capshell: invalid capshell.json:", e);
            }
            syncSystem.restart();
        }
    }

    FileView {
        id: colorsFile
        path: Quickshell.env("CAPSHELL_COLORS") || (Config.configDir + "/colors.json")
        watchChanges: true
        atomicWrites: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.custom = JSON.parse(text());
            } catch (e) {
                root.custom = {};
            }
            syncSystem.restart();
        }
        onLoadFailed: root.custom = {}
    }
}
