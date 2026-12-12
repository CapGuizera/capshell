import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import qs.services
import qs.components

// Overview: weather, user, clock, calendar, resources and media.
Item {
    implicitHeight: 352

RowLayout {
    id: root
    anchors.fill: parent
    spacing: 10

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            // ---- weather
            Card {
                Layout.fillWidth: true
                implicitHeight: 92
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    spacing: 16
                    Icon {
                        name: Weather.ok ? Weather.icon(Weather.current.code, Weather.current.is_day) : "cloud"
                        size: 40
                        stroke: 1.6
                        color: Theme.accent
                    }
                    ColumnLayout {
                        spacing: 2
                        Txt {
                            text: Weather.ok ? Weather.current.temp + (Weather.w.units === "imperial" ? "°F" : "°C") : "–"
                            font.pixelSize: 24
                            font.weight: Font.Bold
                            color: Theme.accent
                        }
                        Txt {
                            text: Weather.ok ? Lang.weatherText(Weather.current.code) + " • " + Lang.tr("feels like") + " " + Weather.current.feels + "°" : Lang.tr("Weather unavailable")
                            font.pixelSize: 11
                            color: Theme.textDim
                        }
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Popups.tab = "weather"
                }
            }

            // ---- user
            Card {
                Layout.preferredWidth: 250
                implicitHeight: 92
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 12
                    spacing: 14
                    Item {
                        id: avBox
                        implicitWidth: 58
                        implicitHeight: 58
                        // config "avatar" > ~/.config/capshell/avatar.png > ~/.face
                        property int candidate: 0
                        property int rev: 0
                        readonly property var candidates: [Config.get("avatar"), Config.configDir + "/avatar.png", Config.home + "/.face"].filter(x => !!x)
                        Image {
                            id: avatar
                            anchors.fill: parent
                            cache: false
                            source: Config.demo ? "" : ("file://" + avBox.candidates[Math.min(avBox.candidate, avBox.candidates.length - 1)] + "?r=" + avBox.rev)
                            onStatusChanged: if (status === Image.Error && avBox.candidate < avBox.candidates.length - 1)
                                avBox.candidate++
                            sourceSize: Qt.size(116, 116)
                            fillMode: Image.PreserveAspectCrop
                            visible: false
                        }
                        Rectangle {
                            id: avMask
                            anchors.fill: parent
                            radius: width / 2
                            visible: false
                            layer.enabled: true
                        }
                        MultiEffectCompat {
                            anchors.fill: parent
                            source: avatar
                            maskSource: avMask
                            visible: avatar.status === Image.Ready
                        }
                        Rectangle {
                            visible: avatar.status !== Image.Ready
                            anchors.fill: parent
                            radius: width / 2
                            color: Theme.selected
                            border.width: 1
                            border.color: Theme.alpha(Theme.accent, 0.3)
                            Txt {
                                anchors.centerIn: parent
                                text: (Config.demo ? "U" : (Quickshell.env("USER") || "?").charAt(0).toUpperCase())
                                font.pixelSize: 22
                                font.weight: Font.Bold
                                color: Theme.accent
                            }
                        }
                        // hover: pencil to choose another picture
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: Theme.alpha(Qt.color("#000000"), 0.45)
                            border.width: 1
                            border.color: Theme.alpha(Theme.accent, 0.6)
                            opacity: avMouse.containsMouse ? 1 : 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 140
                                }
                            }
                            Icon {
                                anchors.centerIn: parent
                                name: "pencil"
                                size: 18
                                color: "#ffffff"
                            }
                        }
                        MouseArea {
                            id: avMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (Config.demo || picker.running)
                                    return;
                                Popups.close();
                                picker.running = true;
                            }
                        }
                        Process {
                            id: picker
                            command: [Config.scripts + "/pick-avatar.sh"]
                            onExited: code => {
                                if (code === 0) {
                                    avBox.candidate = 0;
                                    avBox.rev++;
                                }
                            }
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Txt {
                            Layout.fillWidth: true
                            text: Config.demo ? "user@arch" : (Quickshell.env("USER") + "@" + hostFile.text().trim())
                            font.pixelSize: 13
                            font.weight: Font.Bold
                        }
                        RowLayout {
                            spacing: 6
                            Icon {
                                name: "arch"
                                size: 11
                                color: Theme.accent
                            }
                            Txt {
                                text: "Arch Linux • Hyprland"
                                font.pixelSize: 11
                                color: Theme.textDim
                            }
                        }
                        RowLayout {
                            spacing: 6
                            Icon {
                                name: "clock"
                                size: 11
                                color: Theme.accent
                            }
                            Txt {
                                Layout.fillWidth: true
                                text: Lang.tr("up") + " " + Stats.uptimeText()
                                font.pixelSize: 11
                                color: Theme.textDim
                            }
                        }
                    }
                }
                FileView {
                    id: hostFile
                    path: "/etc/hostname"
                    blockLoading: true
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            // ---- clock
            Card {
                Layout.preferredWidth: 124
                Layout.fillHeight: true
                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 2
                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatTime(clock.date, Config.clock24h ? "HH" : "hh")
                        font.pixelSize: 44
                        font.weight: Font.Bold
                        color: Theme.accent
                    }
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 4
                        Repeater {
                            model: 3
                            Rectangle {
                                width: 4
                                height: 4
                                radius: 2
                                color: Theme.accent
                            }
                        }
                    }
                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatTime(clock.date, "mm")
                        font.pixelSize: 44
                        font.weight: Font.Bold
                        color: Theme.accent
                    }
                    Txt {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 8
                        text: Lang.locale.toString(clock.date, "ddd d").replace(".", "")
                        font.pixelSize: 11
                        color: Theme.textDim
                    }
                }
            }

            // ---- calendar
            Card {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Calendar {
                    anchors.fill: parent
                    anchors.margins: 12
                    today: clock.date
                }
            }

            // ---- resource bars
            Card {
                Layout.preferredWidth: 86
                Layout.fillHeight: true
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.bottomMargin: 10
                    spacing: 12
                    Repeater {
                        model: [["cpu", Stats.cpu / 100], ["memory-stick", Stats.memUsed / Stats.memTotal], ["hard-drive", Stats.diskUsed / Stats.diskTotal]]
                        delegate: ColumnLayout {
                            required property var modelData
                            Layout.fillHeight: true
                            spacing: 8
                            Rectangle {
                                Layout.fillHeight: true
                                Layout.alignment: Qt.AlignHCenter
                                implicitWidth: 6
                                radius: 3
                                color: Theme.track
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: Math.max(6, parent.height * Math.min(1, modelData[1]))
                                    radius: 3
                                    color: Theme.accent
                                    Behavior on height {
                                        NumberAnimation {
                                            duration: 400
                                        }
                                    }
                                }
                            }
                            Icon {
                                Layout.alignment: Qt.AlignHCenter
                                name: modelData[0]
                                size: 12
                                color: Theme.textDim
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- media
    Card {
        Layout.preferredWidth: 184
        Layout.fillHeight: true
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 6
            Item {
                Layout.fillHeight: true
            }
            Item {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 130
                implicitHeight: 130
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 6
                    radius: width / 2
                    color: Theme.alpha(Theme.accent, 0.16)
                }
                AlbumArt {
                    anchors.fill: parent
                    anchors.margins: 10
                    circle: true
                    visible: hasArt
                    RotationAnimation on rotation {
                        running: Media.playing
                        from: 0
                        to: 360
                        duration: 12000
                        loops: Animation.Infinite
                    }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 36
                    height: 36
                    radius: 18
                    color: Theme.accent
                    Rectangle {
                        anchors.centerIn: parent
                        width: 9
                        height: 9
                        radius: 5
                        color: Theme.onAccent
                    }
                }
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Theme.track
                        strokeWidth: 3
                        PathAngleArc {
                            centerX: 65
                            centerY: 65
                            radiusX: 63
                            radiusY: 63
                            startAngle: -90
                            sweepAngle: 360
                        }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Theme.accent
                        strokeWidth: 3
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 65
                            centerY: 65
                            radiusX: 63
                            radiusY: 63
                            startAngle: -90
                            sweepAngle: 360 * Math.max(0.01, Media.progress >= 0 ? Media.progress : (Media.active ? 1 : 0))
                        }
                    }
                }
            }
            Txt {
                Layout.fillWidth: true
                Layout.topMargin: 10
                horizontalAlignment: Text.AlignHCenter
                text: Media.active ? Media.title : Lang.tr("Nothing playing")
                font.weight: Font.Bold
                color: Theme.accent
            }
            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Media.artist
                font.pixelSize: 11
                color: Theme.textDim
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 4
                PillButton {
                    icon: "skip-back"
                    onClicked: Media.previous()
                }
                PillButton {
                    icon: Media.playing ? "pause" : "play"
                    iconSize: 17
                    onClicked: Media.toggle()
                }
                PillButton {
                    icon: "skip-forward"
                    onClicked: Media.next()
                }
            }
            Item {
                Layout.fillHeight: true
            }
        }
        MouseArea {
            anchors.fill: parent
            z: -1
            cursorShape: Qt.PointingHandCursor
            onClicked: Popups.tab = "media"
        }
    }
}
}
