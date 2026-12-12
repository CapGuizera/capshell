import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.services
import qs.components

ColumnLayout {
    id: root
    spacing: 12

    Component.onCompleted: Media.visualizerUsers++
    Component.onDestruction: Media.visualizerUsers--

    // nada tocando
    ColumnLayout {
        visible: !Media.active
        Layout.fillWidth: true
        Layout.topMargin: 30
        Layout.bottomMargin: 30
        spacing: 6
        Icon {
            Layout.alignment: Qt.AlignHCenter
            name: "music-2"
            size: 28
            color: Theme.textFaint
        }
        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: Lang.tr("Nothing playing")
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: Theme.textDim
        }
        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: Lang.tr("Open a player or YouTube Music in the browser")
            color: Theme.textFaint
            font.pixelSize: 11
        }
    }

    RowLayout {
        visible: Media.active
        Layout.fillWidth: true
        Layout.leftMargin: 6
        Layout.topMargin: 6
        spacing: 20

        AlbumArt {
            implicitWidth: 214
            implicitHeight: 214
            radius: 14
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Txt {
                text: (Media.playing ? Lang.tr("Now playing") : Lang.tr("Paused")) + " · " + Media.sourceName
                mono: true
                font.pixelSize: 10
                font.letterSpacing: 1.3
                font.capitalization: Font.AllUppercase
                color: Theme.accent
            }
            Txt {
                Layout.fillWidth: true
                text: Media.title
                font.pixelSize: 26
                font.weight: Font.Bold
            }
            Txt {
                Layout.fillWidth: true
                text: [Media.artist, Media.album].filter(x => x).join(" • ")
                color: Theme.textDim
            }

            // visualizador
            Item {
                Layout.fillWidth: true
                Layout.topMargin: 10
                implicitHeight: 38
                Row {
                    anchors.bottom: parent.bottom
                    spacing: 3
                    Repeater {
                        model: Media.barCount
                        delegate: Rectangle {
                            required property int index
                            readonly property real v: Media.bars.length ? (Media.bars[index] ?? 0) : (Media.playing ? 0.12 : 0.06)
                            width: (parent.parent.width - 3 * (Media.barCount - 1)) / Media.barCount
                            height: Math.max(3, 38 * Math.min(1, v))
                            anchors.bottom: parent.bottom
                            radius: 2
                            color: Theme.alpha(Theme.accent, 0.85)
                            Behavior on height {
                                NumberAnimation {
                                    duration: 60
                                }
                            }
                        }
                    }
                }
            }

            // progresso
            Item {
                Layout.fillWidth: true
                Layout.topMargin: 10
                implicitHeight: 10
                ProgressLine {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    implicitHeight: 4
                    value: Media.progress >= 0 ? Media.progress : 0
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: Media.progress >= 0
                    cursorShape: Qt.PointingHandCursor
                    onClicked: e => Media.seekTo(e.x / width)
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Txt {
                    text: Media.positionKnown ? Media.fmt(Media.position) : "--:--"
                    mono: true
                    font.pixelSize: 10
                    color: Theme.textDim
                }
                Item {
                    Layout.fillWidth: true
                }
                Txt {
                    text: Media.length > 0 ? Media.fmt(Media.length) : "--:--"
                    mono: true
                    font.pixelSize: 10
                    color: Theme.textDim
                }
            }

            // controles
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 6
                PillButton {
                    icon: "shuffle"
                    opacity: Media.shuffleSupported ? 1 : 0.35
                    iconColor: Media.shuffle ? Theme.accent : Theme.textDim
                    onClicked: Media.toggleShuffle()
                }
                PillButton {
                    icon: "skip-back"
                    iconSize: 17
                    onClicked: Media.previous()
                }
                Rectangle {
                    implicitWidth: 46
                    implicitHeight: 46
                    radius: 14
                    color: playM.containsMouse ? Qt.lighter(Theme.accent, 1.1) : Theme.accent
                    Icon {
                        anchors.centerIn: parent
                        name: Media.playing ? "pause" : "play"
                        size: 20
                        stroke: 2.4
                        color: Theme.onAccent
                    }
                    MouseArea {
                        id: playM
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Media.toggle()
                    }
                }
                PillButton {
                    icon: "skip-forward"
                    iconSize: 17
                    onClicked: Media.next()
                }
                PillButton {
                    icon: Media.loopState === MprisLoopState.Track ? "repeat-1" : "repeat"
                    opacity: Media.loopSupported ? 1 : 0.35
                    iconColor: Media.loopState !== MprisLoopState.None ? Theme.accent : Theme.textDim
                    onClicked: Media.cycleLoop()
                }
                Item {
                    Layout.fillWidth: true
                }
                Slider {
                    implicitWidth: 160
                    icon: "volume-2"
                    showValue: false
                    visible: Media.volumeSupported
                    value: Media.volume
                    onMoved: v => Media.setVolume(v)
                }
            }
        }
    }

    // fontes de audio (outros players abertos)
    Card {
        visible: Media.active && (Media.players.length > 1 || Config.demo)
        Layout.fillWidth: true
        implicitHeight: srcCol.implicitHeight + 20
        ColumnLayout {
            id: srcCol
            anchors.fill: parent
            anchors.margins: 10
            spacing: 2
            SectionLabel {
                text: Lang.tr("Sources")
                Layout.leftMargin: 6
                Layout.bottomMargin: 4
            }
            Repeater {
                model: Config.demo ? [{ t: "Midnight Signal", a: "YouTube Music", i: "youtubemusic", cur: true }, { t: "Lo-fi beats to code to", a: "Spotify", i: "spotify", cur: false }, { t: "conference-talk.mkv", a: "mpv", i: "music-2", cur: false }] : Media.players.map(p => ({ t: p.trackTitle || p.identity, a: Media.sourceOf(p), i: Media.iconOf(p), cur: p === Media.player, p: p }))
                delegate: ListRow {
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    implicitHeight: 32
                    icon: modelData.i
                    text: modelData.t
                    selected: modelData.cur
                    trailing: modelData.a
                    onClicked: if (modelData.p)
                        Media.chosen = modelData.p
                }
            }
        }
    }
}
