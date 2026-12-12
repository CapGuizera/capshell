pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Clima (scripts/weather.py, Open-Meteo). Atualiza a cada 15 minutos.
Singleton {
    id: root

    property var w: Config.demo ? demoData : ({})
    readonly property bool ok: w.ok === true
    readonly property var current: w.current ?? ({})
    readonly property var today: w.today ?? ({})
    readonly property var hourly: w.hourly ?? []
    readonly property var daily: w.daily ?? []
    readonly property string unit: "°"

    // codigo WMO -> icone lucide
    function icon(code, isDay) {
        const day = isDay === undefined || isDay === 1 || isDay === true;
        if (code === 0)
            return day ? "sun" : "moon";
        if (code === 1 || code === 2)
            return day ? "cloud-sun" : "cloud-moon";
        if (code === 3)
            return "cloud";
        if (code === 45 || code === 48)
            return "cloud-fog";
        if (code >= 51 && code <= 57)
            return "cloud-drizzle";
        if (code >= 61 && code <= 67)
            return "cloud-rain";
        if (code >= 80 && code <= 82)
            return day ? "cloud-sun-rain" : "cloud-moon-rain";
        if ((code >= 71 && code <= 77) || code === 85 || code === 86)
            return "cloud-snow";
        if (code >= 95)
            return "cloud-lightning";
        return "cloud";
    }

    function dayName(dateStr, i) {
        if (i === 0)
            return Lang.tr("Today");
        const d = new Date(dateStr + "T12:00:00");
        const n = Lang.locale.dayName(d.getDay(), Locale.ShortFormat);
        return n.charAt(0).toUpperCase() + n.slice(1).replace(".", "");
    }

    function refresh() {
        if (!Config.demo)
            proc.running = true;
    }

    Process {
        id: proc
        command: ["python3", Config.scripts + "/weather.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    if (d.ok)
                        root.w = d;
                } catch (e) {}
            }
        }
    }

    // mostra o ultimo clima salvo logo ao iniciar
    FileView {
        path: Config.cacheDir + "/weather.json"
        onLoaded: {
            if (root.ok || Config.demo)
                return;
            try {
                root.w = JSON.parse(text());
            } catch (e) {}
        }
    }

    Timer {
        interval: 15 * 60 * 1000
        repeat: true
        running: !Config.demo
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    // config.json mudou (cidade/unidades): busca de novo
    Connections {
        target: Config
        function onUserChanged() {
            refreshLater.restart();
        }
    }
    Timer {
        id: refreshLater
        interval: 1500
        onTriggered: root.refresh()
    }

    readonly property var demoData: ({
            ok: true,
            city: "Lisbon",
            units: "metric",
            current: { temp: 7, feels: 4, humidity: 71, wind: 12, visibility: 9, code: 2, is_day: 1 },
            today: { max: 9, min: 2, sunrise: "07:42", sunset: "16:41" },
            hourly: [{ time: "20:00", temp: 6, code: 3, is_day: 0 }, { time: "21:00", temp: 5, code: 2, is_day: 0 }, { time: "22:00", temp: 4, code: 0, is_day: 0 }, { time: "23:00", temp: 3, code: 0, is_day: 0 }, { time: "00:00", temp: 3, code: 3, is_day: 0 }, { time: "01:00", temp: 2, code: 3, is_day: 0 }],
            daily: [{ date: "2026-12-12", max: 9, min: 2, code: 2 }, { date: "2026-12-13", max: 8, min: 3, code: 63 }, { date: "2026-12-14", max: 6, min: 1, code: 3 }, { date: "2026-12-15", max: 5, min: -1, code: 1 }, { date: "2026-12-16", max: 7, min: 2, code: 2 }]
        })
}
