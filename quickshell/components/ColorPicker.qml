import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services

// Bar colors: accent from the wallpaper (HyDE wallbash) or a chosen color,
// background from the wallpaper, tinted with the accent, or plain black.
ColumnLayout {
    id: root
    spacing: 8
    property int swatch: 22
    property int columns: 7
    property int gap: 7

    // visual picker (saturation/brightness square + hue bar), opened from the preview dot
    property bool picking: false
    property real ph: 0
    property real ps: 0.6
    property real pv: 0.95
    readonly property color picked: Qt.hsva(ph, ps, pv, 1)
    function openPicker() {
        const c = Qt.color(Theme.accent);
        ph = c.hsvHue < 0 ? 0 : c.hsvHue;
        ps = c.hsvSaturation;
        pv = c.hsvValue;
        picking = true;
    }
    Component.onCompleted: if (Config.demo && Quickshell.env("CAPSHELL_DEMO_PICKER") === "1")
        openPicker()
    function hexOf(c) {
        return c.toString().slice(0, 7).toLowerCase();
    }

    SectionLabel {
        text: root.picking ? Lang.tr("Custom color") : Lang.tr("Accent")
    }

    ColumnLayout {
        visible: root.picking
        Layout.fillWidth: true
        spacing: 8
        // saturation (x) / brightness (y)
        Rectangle {
            id: sv
            Layout.fillWidth: true
            implicitHeight: 92
            radius: 8
            color: Qt.hsva(root.ph, 1, 1, 1)
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#ffffffff" }
                    GradientStop { position: 1; color: "#00ffffff" }
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                border.width: 1
                border.color: Theme.cardBorder
                gradient: Gradient {
                    GradientStop { position: 0; color: "#00000000" }
                    GradientStop { position: 1; color: "#ff000000" }
                }
            }
            Rectangle {
                width: 14
                height: 14
                radius: 7
                x: root.ps * sv.width - 7
                y: (1 - root.pv) * sv.height - 7
                color: root.picked
                border.width: 2
                border.color: "white"
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.CrossCursor
                function set(m) {
                    root.ps = Math.max(0, Math.min(1, m.x / width));
                    root.pv = Math.max(0, Math.min(1, 1 - m.y / height));
                }
                onPressed: m => set(m)
                onPositionChanged: m => set(m)
            }
        }
        // hue
        Rectangle {
            id: hueBar
            Layout.fillWidth: true
            implicitHeight: 12
            radius: 6
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0 / 6; color: "#ff0000" }
                GradientStop { position: 1 / 6; color: "#ffff00" }
                GradientStop { position: 2 / 6; color: "#00ff00" }
                GradientStop { position: 3 / 6; color: "#00ffff" }
                GradientStop { position: 4 / 6; color: "#0000ff" }
                GradientStop { position: 5 / 6; color: "#ff00ff" }
                GradientStop { position: 6 / 6; color: "#ff0000" }
            }
            Rectangle {
                width: 14
                height: 14
                radius: 7
                y: -1
                x: root.ph * hueBar.width - 7
                color: Qt.hsva(root.ph, 1, 1, 1)
                border.width: 2
                border.color: "white"
            }
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                function set(m) {
                    root.ph = Math.max(0, Math.min(0.999, (m.x - 4) / hueBar.width));
                }
                onPressed: m => set(m)
                onPositionChanged: m => set(m)
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Rectangle {
                implicitWidth: root.swatch
                implicitHeight: root.swatch
                radius: width / 2
                color: root.picked
                border.width: 1
                border.color: Theme.alpha(Theme.text, 0.2)
            }
            Txt {
                text: root.hexOf(root.picked)
                mono: true
                font.pixelSize: 12
            }
            Item {
                Layout.fillWidth: true
            }
            SmallButton {
                text: Lang.tr("Cancel")
                onClicked: root.picking = false
            }
            SmallButton {
                text: Lang.tr("Apply")
                primary: true
                onClicked: {
                    Theme.setColors(root.hexOf(root.picked));
                    root.picking = false;
                }
            }
        }
    }

    GridLayout {
        visible: !root.picking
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

    // custom hex; the dot opens the visual picker
    RowLayout {
        visible: !root.picking
        Layout.fillWidth: true
        Layout.topMargin: 2
        spacing: 8
        Rectangle {
            implicitWidth: root.swatch
            implicitHeight: root.swatch
            radius: width / 2
            color: hex.valid ? "#" + hex.text : Theme.accent
            border.width: dm.containsMouse ? 2 : 1
            border.color: dm.containsMouse ? Theme.text : Theme.alpha(Theme.text, 0.2)
            Icon {
                anchors.centerIn: parent
                visible: dm.containsMouse
                name: "swatch-book"
                size: 11
                color: Theme.mix(parent.color, Qt.color("#000000"), 0.65)
            }
            MouseArea {
                id: dm
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.openPicker()
            }
            Tip {
                show: dm.containsMouse
                text: Lang.tr("Pick a color")
            }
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
                // eyedropper: any color on the screen (hyprpicker)
                Rectangle {
                    visible: root.hasPicker
                    implicitWidth: 24
                    implicitHeight: 22
                    radius: 6
                    color: pm.containsMouse ? Theme.hover : "transparent"
                    Icon {
                        anchors.centerIn: parent
                        name: "pipette"
                        size: 13
                        color: Theme.textDim
                    }
                    MouseArea {
                        id: pm
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Popups.close();
                            eyedropper.running = true;
                        }
                    }
                    Tip {
                        show: pm.containsMouse
                        text: Lang.tr("Pick from the screen")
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
        visible: !root.picking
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
        visible: !root.picking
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

    property bool hasPicker: false
    Process {
        running: true
        command: ["sh", "-c", "command -v hyprpicker"]
        onExited: code => root.hasPicker = code === 0
    }

    // terminal background: follow HyDE (wallpaper, translucent) or use the bar's background
    RowLayout {
        visible: !root.picking
        Layout.fillWidth: true
        Layout.topMargin: 2
        spacing: 6
        SectionLabel {
            text: Lang.tr("Terminal")
            Layout.preferredWidth: 78
        }
        Repeater {
            model: [["auto", "Automatic"], ["bar", "Same as bar"]]
            delegate: Rectangle {
                id: tseg
                required property var modelData
                readonly property bool on: Theme.terminalChoice === modelData[0]
                Layout.fillWidth: true
                implicitHeight: 26
                radius: 8
                color: on ? Theme.selected : tm.containsMouse ? Theme.hover : Theme.card
                border.width: 1
                border.color: on ? Theme.alpha(Theme.accent, 0.45) : Theme.cardBorder
                Txt {
                    anchors.centerIn: parent
                    text: Lang.tr(tseg.modelData[1])
                    font.pixelSize: 11
                    font.weight: tseg.on ? Font.DemiBold : Font.Medium
                    color: tseg.on ? Theme.accent : Theme.text
                }
                MouseArea {
                    id: tm
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.setColors(undefined, undefined, undefined, tseg.modelData[0])
                }
            }
        }
    }
    Process {
        id: eyedropper
        command: ["hyprpicker", "-f", "hex", "-b"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/#?([0-9a-fA-F]{6})/);
                if (m)
                    Theme.setColors("#" + m[1].toLowerCase());
            }
        }
    }

    component Tip: Rectangle {
        property bool show: false
        property alias text: tipTxt.text
        visible: show
        anchors.bottom: parent.top
        anchors.bottomMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: tipTxt.implicitWidth + 12
        implicitHeight: 20
        radius: 5
        color: Theme.mix(Theme.base, Theme.text, 0.12)
        z: 10
        Txt {
            id: tipTxt
            anchors.centerIn: parent
            font.pixelSize: 10
        }
    }

    component SmallButton: Rectangle {
        id: sbtn
        property string text
        property bool primary: false
        signal clicked
        implicitWidth: sbt.implicitWidth + 18
        implicitHeight: 24
        radius: 7
        color: primary ? (sbm.containsMouse ? Theme.mix(Theme.accent, Theme.text, 0.15) : Theme.accent) : sbm.containsMouse ? Theme.hover : Theme.card
        border.width: primary ? 0 : 1
        border.color: Theme.cardBorder
        Txt {
            id: sbt
            anchors.centerIn: parent
            text: sbtn.text
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: sbtn.primary ? Theme.onAccent : Theme.text
        }
        MouseArea {
            id: sbm
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sbtn.clicked()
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
