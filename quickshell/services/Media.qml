pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

// Active media player via MPRIS: YouTube Music in the browser, Spotify, mpv...
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    property var chosen: null
    property var lastPlaying: null

    readonly property var player: {
        if (chosen && players.indexOf(chosen) >= 0)
            return chosen;
        const playing = players.filter(p => p.isPlaying);
        if (playing.length)
            return playing.indexOf(lastPlaying) >= 0 ? lastPlaying : playing[0];
        if (lastPlaying && players.indexOf(lastPlaying) >= 0)
            return lastPlaying;
        return players.length ? players[0] : null;
    }

    readonly property bool active: Config.demo || (player !== null && (player.trackTitle || "") !== "")
    readonly property bool playing: Config.demo ? demoPlaying : (player?.isPlaying ?? false)
    readonly property string title: Config.demo ? "Midnight Signal" : (player?.trackTitle ?? "")
    readonly property string artist: Config.demo ? "Neon Harbor" : (player?.trackArtist ?? "")
    readonly property string album: Config.demo ? "Low Orbit" : (/^unknown$/i.test(player?.trackAlbum ?? "") ? "" : (player?.trackAlbum ?? ""))
    readonly property string artUrl: Config.demo ? Quickshell.shellDir + "/assets/demo-cover.png" : (player?.trackArtUrl ?? "")
    // Browsers hand MPRIS a tiny cover (Firefox: 60x60). For YouTube / YouTube Music we
    // try the video's HD thumbnail first: for songs it is the album art centered in a
    // 1280x720 frame, so a square center crop gives a sharp 720x720 cover.
    readonly property string youtubeId: {
        const m = url.match(/[?&]v=([A-Za-z0-9_-]{6,})/) || url.match(/youtu\.be\/([A-Za-z0-9_-]{6,})/);
        return m ? m[1] : "";
    }
    readonly property var artCandidates: {
        const out = [];
        if (!Config.demo && youtubeId !== "" && Config.get("media.hdCovers"))
            for (const v of ["hq720", "maxresdefault", "hqdefault"])
                out.push("https://i.ytimg.com/vi/" + youtubeId + "/" + v + ".jpg");
        if (artUrl !== "")
            out.push(artUrl);
        return out;
    }
    readonly property real length: Config.demo ? 287 : ((player && player.lengthSupported && player.length > 0) ? player.length : 0)
    property real position: 0
    // Firefox does not report the position: only show times when the player really reports them
    property bool positionKnown: Config.demo
    readonly property real progress: length > 0 ? Math.min(1, position / length) : -1
    readonly property bool shuffle: player?.shuffle ?? false
    readonly property bool shuffleSupported: Config.demo || (player?.shuffleSupported ?? false)
    readonly property int loopState: player?.loopState ?? MprisLoopState.None
    readonly property bool loopSupported: Config.demo || (player?.loopSupported ?? false)
    readonly property real volume: Config.demo ? 0.62 : (player?.volume ?? 1)
    readonly property bool volumeSupported: Config.demo || (player?.volumeSupported ?? false)
    property bool demoPlaying: true

    readonly property string url: player?.metadata?.["xesam:url"] ?? ""
    readonly property string sourceName: Config.demo ? "YouTube Music" : sourceOf(player)
    readonly property string sourceIcon: Config.demo ? "youtubemusic" : iconOf(player)

    function sourceOf(p) {
        if (!p)
            return "";
        const u = p.metadata?.["xesam:url"] ?? "";
        if (u.indexOf("music.youtube.com") >= 0)
            return "YouTube Music";
        if (u.indexOf("youtube.com") >= 0)
            return "YouTube";
        if (u.indexOf("soundcloud.com") >= 0)
            return "SoundCloud";
        return p.identity || "Player";
    }
    function iconOf(p) {
        if (!p)
            return "music";
        const id = (p.identity + " " + (p.desktopEntry ?? "")).toLowerCase();
        const u = p.metadata?.["xesam:url"] ?? "";
        if (u.indexOf("music.youtube.com") >= 0)
            return "youtubemusic";
        if (id.indexOf("spotify") >= 0)
            return "spotify";
        return "music-2";
    }

    function toggle() {
        if (Config.demo)
            demoPlaying = !demoPlaying;
        else if (player?.canTogglePlaying)
            player.togglePlaying();
    }
    function next() {
        if (player?.canGoNext)
            player.next();
    }
    function previous() {
        if (player?.canGoPrevious)
            player.previous();
    }
    function seekTo(frac) {
        if (player?.canSeek && length > 0) {
            player.position = frac * length;
            position = frac * length;
        }
    }
    function toggleShuffle() {
        if (player?.shuffleSupported)
            player.shuffle = !player.shuffle;
    }
    function cycleLoop() {
        if (!player?.loopSupported)
            return;
        player.loopState = player.loopState === MprisLoopState.None ? MprisLoopState.Playlist : player.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None;
    }
    function setVolume(v) {
        if (player?.volumeSupported)
            player.volume = Math.max(0, Math.min(1, v));
    }

    function fmt(sec) {
        sec = Math.max(0, Math.floor(sec));
        const m = Math.floor(sec / 60), s = sec % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    // remember which player played last
    Instantiator {
        model: Mpris.players
        delegate: Connections {
            required property var modelData
            target: modelData
            function onIsPlayingChanged() {
                if (modelData.isPlaying)
                    root.lastPlaying = modelData;
            }
            function onPostTrackChanged() {
                if (modelData === root.player)
                    root.position = 0;
            }
        }
    }

    onPlayerChanged: if (!Config.demo) {
        position = player?.position ?? 0;
        positionKnown = position > 0;
    }

    // position: browsers do not always report it (Firefox returns 0), so count locally
    Timer {
        interval: 1000
        repeat: true
        running: root.playing
        onTriggered: {
            if (Config.demo) {
                root.position = (root.position + 1) % root.length;
                return;
            }
            const p = root.player;
            if (!p)
                return;
            p.positionChanged();
            if (p.positionSupported && p.position > 0) {
                root.position = p.position;
                root.positionKnown = true;
            } else
                root.position += 1;
        }
    }
    Component.onCompleted: if (Config.demo)
        position = 131

    // ---- visualizer (cava) only while a media panel is open
    property int visualizerUsers: 0
    property var bars: []
    readonly property int barCount: 32

    Process {
        id: cava
        running: root.visualizerUsers > 0 && !Config.demo
        command: ["sh", "-c", "mkdir -p \"$1\" && printf '%s\\n' '[general]' 'bars = 32' 'framerate = 30' '[output]' 'method = raw' 'raw_target = /dev/stdout' 'data_format = ascii' 'ascii_max_range = 100' 'bar_delimiter = 59' 'frame_delimiter = 10' > \"$1/cava.conf\" && exec cava -p \"$1/cava.conf\"", "sh", Config.cacheDir]
        stdout: SplitParser {
            onRead: data => {
                const v = data.split(";").filter(x => x !== "").map(x => parseInt(x) / 100);
                if (v.length)
                    root.bars = v;
            }
        }
        onRunningChanged: if (!running)
            root.bars = []
    }

    // demo: fake animated bars
    Timer {
        running: Config.demo && root.visualizerUsers > 0
        interval: 70
        repeat: true
        onTriggered: {
            const out = [];
            const t = Date.now() / 400;
            for (let i = 0; i < root.barCount; i++)
                out.push(Math.max(0.08, 0.5 + 0.35 * Math.sin(t + i * 0.7) * Math.cos(t * 0.6 + i * 0.3) + (Math.random() - 0.5) * 0.25));
            root.bars = out;
        }
    }
}
