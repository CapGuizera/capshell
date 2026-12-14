import QtQuick
import QtQuick.Layouts
import qs.services

// Bar colors: accent from the wallpaper (HyDE wallbash) or a chosen color,
// background from the wallpaper, tinted with the accent, or plain black.
ColumnLayout {
    id: root
    spacing: 8
    property int swatch: 22
    property int columns: 7
    property int gap: 7

    SectionLabel {
        text: Lang.tr("Accent")
    }

    GridLayout {
        columns: root.columns
        rowSpacing: root.gap
        columnSpacing: root.gap

        // first swatch: follow the wallpaper
        Swatch {
            fill: Theme.wallAccent
            selected: Theme.accentChoice === "wallpaper"
            iconName: "image"
            tip: Lang.tr("Wallpaper")
            onClicked: Theme.setColors("wallpaper")
        }
        Repeater {
            model: Theme.presets
            delegate: Swatch {
                required property var modelData
                fill: modelData.color
                selected: Theme.accentChoice === modelData.color
                tip: Lang.tr(modelData.name)
                onClicked: Theme.setColors(modelData.color)
            }
        }
    }

    // custom hex
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 2
        spacing: 8
        Rectangle {
            implicitWidth: root.swatch
            implicitHeight: root.swatch
            radius: width / 2
            color: hex.valid ? "#" + hex.text : Theme.accent
            border.width: 1
            border.color: Theme.alpha(Theme.text, 0.2)
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 28
            radius: 8
            color: Theme.card
            border.width: 1
            border.color: hex.activeFocus ? Theme.alpha(Theme.accent, 0.6) : Theme.cardBorder
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 4
                spacing: 2
                Txt {
                    text: "#"
                    mono: true
                    color: Theme.textFaint
                }
                TextInput {
                    id: hex
                    readonly property bool valid: /^[0-9a-fA-F]{6}$/.test(text)
                    Layout.fillWidth: true
                    text: Theme.accentChoice !== "wallpaper" ? Theme.accentChoice.slice(1) : ""
                    maximumLength: 6
                    validator: RegularExpressionValidator {
                        regularExpression: /[0-9a-fA-F]{0,6}/
                    }
                    font.family: Theme.mono
                    font.pixelSize: 12
                    color: Theme.text
                    selectionColor: Theme.alpha(Theme.accent, 0.4)
                    selectByMouse: true
                    clip: true
                    onAccepted: if (valid)
                        Theme.setColors("#" + text.toLowerCase())
                    Txt {
                        visible: hex.text === "" && !hex.activeFocus
                        text: Lang.tr("e.g.") + " ff79c6"
                        mono: true
                        font.pixelSize: 11
                        color: Theme.textFaint
                    }
                }
                Rectangle {
                    implicitWidth: applyTxt.implicitWidth + 16
                    implicitHeight: 22
                    radius: 6
                    color: hex.valid ? (am.containsMouse ? Theme.mix(Theme.accent, Theme.text, 0.15) : Theme.accent) : Theme.track
                    Txt {
                        id: applyTxt
                        anchors.centerIn: parent
                        text: Lang.tr("Apply")
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: hex.valid ? Theme.onAccent : Theme.textFaint
                    }
                    MouseArea {
                        id: am
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: hex.valid
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.setColors("#" + hex.text.toLowerCase())
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 8
        SectionLabel {
            text: Lang.tr("Background")
        }
        Item {
            Layout.fillWidth: true
        }
        // the same colors for the terminal, apps, rofi and window borders (HyDE)
        Txt {
            text: Lang.tr("Whole system")
            font.pixelSize: 11
            color: Theme.systemWide ? Theme.text : Theme.textDim
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Theme.setColors(undefined, undefined, !Theme.systemWide)
            }
        }
        Toggle {
            checked: Theme.systemWide
            onToggled: Theme.setColors(undefined, undefined, !Theme.systemWide)
        }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: [["wallpaper", "Wallpaper"], ["tinted", "Tinted"], ["black", "Black"]]
            delegate: Rectangle {
                id: seg
                required property var modelData
                readonly property bool on: Theme.backgroundChoice === modelData[0]
                Layout.fillWidth: true
                implicitHeight: 28
                radius: 8
                color: on ? Theme.selected : sm.containsMouse ? Theme.hover : Theme.card
                border.width: 1
                border.color: on ? Theme.alpha(Theme.accent, 0.45) : Theme.cardBorder
                Txt {
                    anchors.centerIn: parent
                    text: Lang.tr(seg.modelData[1])
                    font.pixelSize: 11
                    font.weight: seg.on ? Font.DemiBold : Font.Medium
                    color: seg.on ? Theme.accent : Theme.text
                }
                MouseArea {
                    id: sm
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.setColors(undefined, seg.modelData[0])
                }
            }
        }
    }

    component Swatch: Item {
        id: sw
        property color fill
        property bool selected
        property string iconName: ""
        property string tip: ""
        signal clicked
        implicitWidth: root.swatch + 6
        implicitHeight: root.swatch + 6
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: sw.selected ? sw.fill : swm.containsMouse ? Theme.alpha(Theme.text, 0.25) : "transparent"
        }
        Rectangle {
            anchors.centerIn: parent
            width: root.swatch - 2
            height: width
            radius: width / 2
            color: sw.fill
            Icon {
                visible: sw.iconName !== ""
                anchors.centerIn: parent
                name: sw.iconName
                size: 11
                color: Theme.mix(sw.fill, Qt.color("#000000"), 0.65)
            }
        }
        MouseArea {
            id: swm
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sw.clicked()
        }
        Rectangle {
            visible: swm.containsMouse && sw.tip !== ""
            anchors.bottom: parent.top
            anchors.bottomMargin: 4
            anchors.horizontalCenter: parent.horizontalCenter
            implicitWidth: tt.implicitWidth + 12
            implicitHeight: 20
            radius: 5
            color: Theme.mix(Theme.base, Theme.text, 0.12)
            z: 10
            Txt {
                id: tt
                anchors.centerIn: parent
                text: sw.tip
                font.pixelSize: 10
            }
        }
    }
}
