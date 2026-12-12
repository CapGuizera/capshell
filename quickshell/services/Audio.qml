pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Volume, microfone e saidas de audio (PipeWire) + chamada de voz do Discord.
Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var nodes: Pipewire.nodes.values

    readonly property var sinks: nodes.filter(n => n.isSink && !n.isStream && n.audio && (n.properties?.["media.class"] ?? "") === "Audio/Sink")

    // streams do Discord numa chamada de voz
    function isDiscordVoice(n) {
        const p = n.properties ?? {};
        const bin = (p["application.process.binary"] ?? "").toLowerCase();
        return n.isStream && (bin.indexOf("discord") >= 0 || bin.indexOf("vesktop") >= 0) && (p["application.name"] ?? "") === "WEBRTC VoiceEngine";
    }
    readonly property var discordMic: nodes.find(n => isDiscordVoice(n) && (n.properties?.["media.class"] ?? "") === "Stream/Input/Audio") ?? null
    readonly property var discordOut: nodes.filter(n => isDiscordVoice(n) && (n.properties?.["media.class"] ?? "") === "Stream/Output/Audio")
    readonly property bool inCall: Config.demo || discordMic !== null
    readonly property bool callMicMuted: discordMic?.audio?.muted ?? false
    readonly property bool callDeafened: discordOut.length > 0 && discordOut.every(n => n.audio?.muted)

    function toggleCallMic() {
        if (discordMic?.audio)
            discordMic.audio.muted = !discordMic.audio.muted;
    }
    function toggleCallDeafen() {
        const v = !callDeafened;
        for (const n of discordOut)
            if (n.audio)
                n.audio.muted = v;
    }

    PwObjectTracker {
        objects: [root.sink, root.source, root.discordMic].concat(root.discordOut).concat(root.sinks)
    }

    readonly property real volume: Config.demo ? 0.51 : (sink?.audio?.volume ?? 0)
    readonly property bool muted: Config.demo ? false : (sink?.audio?.muted ?? false)
    readonly property real micVolume: Config.demo ? 0.70 : (source?.audio?.volume ?? 0)
    readonly property bool micMuted: Config.demo ? false : (source?.audio?.muted ?? false)

    function setVolume(v) {
        if (sink?.audio) {
            sink.audio.muted = false;
            sink.audio.volume = Math.max(0, Math.min(1.5, v));
        }
    }
    function setMic(v) {
        if (source?.audio) {
            source.audio.muted = false;
            source.audio.volume = Math.max(0, Math.min(1.5, v));
        }
    }
    function toggleMute() {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }
    function toggleMicMute() {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }
    function setDefault(node) {
        Pipewire.preferredDefaultAudioSink = node;
    }

    function nodeName(n) {
        return n?.nickname || n?.description || n?.name || "?";
    }
    function nodeIcon(n) {
        const s = ((n?.description ?? "") + " " + (n?.name ?? "")).toLowerCase();
        if (s.indexOf("hdmi") >= 0 || s.indexOf("displayport") >= 0)
            return "monitor";
        if (s.indexOf("headset") >= 0 || s.indexOf("headphone") >= 0 || s.indexOf("bluez") >= 0 || s.indexOf("usb") >= 0)
            return "headphones";
        return "speaker";
    }

    readonly property string icon: muted ? "volume-x" : volume > 0.6 ? "volume-2" : volume > 0.2 ? "volume-1" : "volume"

    readonly property var demoSinks: [
        { name: "Speakers", icon: "speaker", active: false },
        { name: "Headphones", icon: "headphones", active: true },
        { name: "HDMI • Monitor", icon: "monitor", active: false }
    ]
}
