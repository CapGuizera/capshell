pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Cores e fontes. As cores vem do wallbash do HyDE: o template
// ~/.config/hyde/wallbash/always/capshell.dcol gera ~/.cache/hyde/wallbash/capshell.json
// a cada troca de tema/wallpaper, e este arquivo e observado. Sem ele, usa a paleta padrao.
Singleton {
    id: root

    property var pal: ({})

    readonly property bool dark: (pal.mode ?? "dark") !== "light"

    // ---- paleta base
    readonly property color base: pal.pry1 ?? "#0b0d17"
    readonly property color base2: pal.pry2 ?? "#141827"
    readonly property color text: pal.txt1 ?? "#dfe5f5"
    readonly property color accent: pickAccent()

    function pickAccent() {
        // cor de destaque: um tom claro e saturado do proprio tema
        const c = [pal.a1_8, pal.a3_8, pal.a2_8, pal.a4_8, pal.a1_7].filter(x => !!x);
        if (!c.length)
            return "#8fb2ff";
        let best = c[0], score = -1;
        for (const h of c) {
            const q = Qt.color(h);
            const s = q.hsvSaturation * (dark ? q.hsvValue : 1 - q.hsvValue * 0.5);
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

    // ---- superficies (todas translucidas: o Hyprland desfoca o que esta atras)
    readonly property color pill: alpha(mix(base, text, 0.03), 0.78)
    readonly property color pillBorder: alpha(text, 0.07)
    readonly property color panel: alpha(mix(base, text, 0.035), 0.86)
    readonly property color panelBorder: alpha(text, 0.08)
    readonly property color card: alpha(text, 0.035)
    readonly property color cardBorder: alpha(text, 0.06)
    readonly property color hover: alpha(text, 0.06)
    readonly property color selected: alpha(accent, 0.15)
    readonly property color track: alpha(text, 0.09)

    // ---- texto
    readonly property color textDim: alpha(text, 0.62)
    readonly property color textFaint: alpha(text, 0.36)
    readonly property color onAccent: dark ? mix(base, "#000000", 0.2) : "#ffffff"

    // ---- cores fixas de estado
    readonly property color good: "#7ddc9a"
    readonly property color warn: "#f2c86b"
    readonly property color bad: "#f2777a"

    // ---- fontes
    readonly property string sans: pickFont(["Inter Variable", "Inter", "Cantarell", "Noto Sans", "sans-serif"])
    readonly property string mono: pickFont(["JetBrains Mono", "JetBrainsMono Nerd Font", "CaskaydiaCove Nerd Font Mono", "monospace"])

    function pickFont(list) {
        const fams = Qt.fontFamilies();
        for (const f of list)
            if (fams.indexOf(f) >= 0)
                return f;
        return list[list.length - 1];
    }

    // ---- medidas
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
                console.warn("capshell: capshell.json invalido:", e);
            }
        }
    }
}
