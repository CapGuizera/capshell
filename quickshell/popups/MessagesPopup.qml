import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Mensagens recentes do Discord/Telegram (das notificacoes) + chamada de voz.
PopupCard {
    id: root
    implicitWidth: 320
    readonly property string app: Popups.msgApp
    readonly property bool isDiscord: app === "discord"
    readonly property bool running: isDiscord ? Messages.discordRunning : Messages.telegramRunning
    readonly property var msgs: Messages.list(app).slice(0, 6)

    Component.onCompleted: Messages.markSeen(app)

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 10
        Icon {
            name: root.isDiscord ? "discord" : "telegram"
            size: 17
            color: Theme.accent
        }
        Txt {
            Layout.fillWidth: true
            text: root.isDiscord ? "Discord" : "Telegram"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Rectangle {
            implicitWidth: 7
            implicitHeight: 7
            radius: 4
            color: root.running ? Theme.good : Theme.textFaint
        }
        Txt {
            text: root.running ? Lang.tr("Online") : Lang.tr("Not running")
            font.pixelSize: 11
            color: Theme.textDim
        }
    }

    // chamada de voz em andamento (detectada pelos streams do Discord no PipeWire)
    Card {
        visible: root.isDiscord && Audio.inCall
        Layout.fillWidth: true
        implicitHeight: 50
        color: Theme.selected
        border.color: Theme.alpha(Theme.accent, 0.18)
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 8
            spacing: 12
            Icon {
                name: "audio-lines"
                size: 17
                color: Theme.accent
            }
            ColumnLayout {
                spacing: 1
                Layout.fillWidth: true
                Txt {
                    Layout.fillWidth: true
                    text: Lang.tr("Voice connected")
                    font.weight: Font.DemiBold
                }
                Txt {
                    Layout.fillWidth: true
                    text: Lang.tr("Mute buttons act on this PC")
                    font.pixelSize: 10
                    color: Theme.textDim
                }
            }
            PillButton {
                icon: Audio.callMicMuted ? "mic-off" : "mic"
                iconColor: Audio.callMicMuted ? Theme.bad : Theme.text
                color: Theme.card
                onClicked: Audio.toggleCallMic()
            }
            PillButton {
                icon: "headphones"
                iconColor: Audio.callDeafened ? Theme.bad : Theme.text
                color: Theme.card
                onClicked: Audio.toggleCallDeafen()
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        Repeater {
            model: root.msgs
            delegate: Rectangle {
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 46
                radius: 9
                color: hov.containsMouse ? Theme.hover : "transparent"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 10
                    Rectangle {
                        implicitWidth: 28
                        implicitHeight: 28
                        radius: 14
                        color: Theme.selected
                        Txt {
                            anchors.centerIn: parent
                            text: modelData.title.startsWith("#") ? "#" : (modelData.title.replace(/^@/, "").charAt(0) || "?").toUpperCase()
                            font.weight: Font.Bold
                            font.pixelSize: 11
                            color: Theme.accent
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Txt {
                            Layout.fillWidth: true
                            text: modelData.title
                            font.weight: Font.DemiBold
                        }
                        Txt {
                            Layout.fillWidth: true
                            text: modelData.body
                            font.pixelSize: 11
                            color: Theme.textDim
                            maximumLineCount: 1
                        }
                    }
                    Txt {
                        Layout.alignment: Qt.AlignTop
                        Layout.topMargin: 8
                        text: Messages.ago(modelData.ts)
                        mono: true
                        font.pixelSize: 10
                        color: Theme.textFaint
                    }
                }
                MouseArea {
                    id: hov
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.isDiscord ? Messages.openDiscord() : Messages.openTelegram()
                }
            }
        }
    }

    ColumnLayout {
        visible: root.msgs.length === 0
        Layout.fillWidth: true
        Layout.topMargin: 6
        Layout.bottomMargin: 6
        spacing: 3
        Icon {
            Layout.alignment: Qt.AlignHCenter
            name: "bell"
            size: 20
            color: Theme.textFaint
        }
        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: Lang.tr("No messages yet")
            color: Theme.textDim
        }
        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: Lang.tr("New notifications show up here")
            color: Theme.textFaint
            font.pixelSize: 11
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 2
        spacing: 6
        WideButton {
            Layout.fillWidth: true
            text: root.isDiscord ? Lang.tr("Open Discord") : Lang.tr("Open Telegram")
            onClicked: root.isDiscord ? Messages.openDiscord() : Messages.openTelegram()
        }
        WideButton {
            visible: root.msgs.length > 0 && !Config.demo
            implicitWidth: 70
            text: Lang.tr("Clear")
            onClicked: Messages.clear(root.app)
        }
    }
}
