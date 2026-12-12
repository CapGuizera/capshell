import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Quick settings + network.
RowLayout {
    id: root
    spacing: 10

    ColumnLayout {
        Layout.preferredWidth: 430
        Layout.fillWidth: false
        Layout.alignment: Qt.AlignTop
        spacing: 10

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            rowSpacing: 8
            columnSpacing: 8

            Tile {
                icon: Net.wifiHw ? (Net.wifiOn ? "wifi" : "wifi-off") : "ethernet-port"
                label: Net.wifiHw ? Lang.tr("Wi-Fi") : Lang.tr("Ethernet")
                sub: Net.primary.type !== "none" ? Net.primary.name : Lang.tr("Off")
                on: Net.wifiHw ? Net.wifiOn : Net.primary.type !== "none"
                onClicked: Net.wifiHw ? Net.setWifi(!Net.wifiOn) : Popups.open("network", null, Popups.screen)
            }
            Tile {
                icon: Bt.enabled ? "bluetooth" : "bluetooth-off"
                label: Lang.tr("Bluetooth")
                sub: Bt.enabled ? (Bt.firstConnected || Lang.tr("On")) : Lang.tr("Off")
                on: Bt.enabled
                onClicked: Bt.setEnabled(!Bt.enabled)
            }
            Tile {
                icon: Sys.dnd ? "bell-off" : "bell"
                label: Lang.tr("Focus")
                sub: Sys.dnd ? Lang.tr("On") : Lang.tr("Off")
                on: Sys.dnd
                onClicked: Sys.toggleDnd()
            }
            Tile {
                icon: "moon"
                label: Lang.tr("Night light")
                sub: Sys.nightLight ? Sys.sunTemp + "K" : Lang.tr("Off")
                on: Sys.nightLight
                onClicked: Sys.toggleNightLight()
            }
            Tile {
                icon: "plane"
                label: Lang.tr("Airplane")
                sub: Sys.airplane ? Lang.tr("On") : Lang.tr("Off")
                on: Sys.airplane
                onClicked: Sys.toggleAirplane()
            }
            Tile {
                icon: "coffee"
                label: Lang.tr("Caffeine")
                sub: Sys.caffeine ? Lang.tr("Awake") : Lang.tr("Off")
                on: Sys.caffeine
                onClicked: Sys.caffeine = !Sys.caffeine
            }
        }

        Card {
            Layout.fillWidth: true
            implicitHeight: sliders.implicitHeight + 24
            ColumnLayout {
                id: sliders
                anchors.fill: parent
                anchors.margins: 12
                anchors.leftMargin: 16
                anchors.rightMargin: 14
                spacing: 10
                Slider {
                    Layout.fillWidth: true
                    icon: Audio.icon
                    value: Audio.volume
                    muted: Audio.muted
                    onMoved: v => Audio.setVolume(v)
                    onIconClicked: Audio.toggleMute()
                }
                Slider {
                    Layout.fillWidth: true
                    icon: "sun-medium"
                    value: Sys.brightness
                    onMoved: v => Sys.setBrightness(v)
                }
                Slider {
                    Layout.fillWidth: true
                    icon: Audio.micMuted ? "mic-off" : "mic"
                    value: Audio.micVolume
                    muted: Audio.micMuted
                    onMoved: v => Audio.setMic(v)
                    onIconClicked: Audio.toggleMicMute()
                }
            }
        }

        Card {
            Layout.fillWidth: true
            implicitHeight: picker.implicitHeight + 24
            ColorPicker {
                id: picker
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                anchors.leftMargin: 14
                columns: 13
                swatch: 18
                gap: 4
            }
        }
    }

    // ---- network
    Card {
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: netCol.implicitHeight + 20
        ColumnLayout {
            id: netCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: 2
            SectionLabel {
                text: Net.wifiHw ? Lang.tr("Wi-Fi") + " " + Lang.tr("Networks") : Lang.tr("Network")
                Layout.leftMargin: 6
                Layout.topMargin: 2
                Layout.bottomMargin: 6
            }
            Repeater {
                model: Net.wifiHw && Net.wifiOn ? Net.networks.slice(0, 6) : []
                delegate: ListRow {
                    required property var modelData
                    Layout.fillWidth: true
                    icon: Net.signalIcon(modelData.signal)
                    text: modelData.ssid
                    selected: modelData.active
                    trailing: modelData.active ? Lang.tr("Connected") : ""
                    trailingIcon: modelData.secure ? "lock" : ""
                    onClicked: modelData.active ? null : Popups.open("network", null, Popups.screen)
                }
            }
            ListRow {
                visible: !Net.wifiHw
                Layout.fillWidth: true
                icon: "ethernet-port"
                text: Net.primary.type === "ethernet" ? Net.primary.name : Lang.tr("Disconnected")
                sub: Net.primary.ip || ""
                selected: Net.primary.type === "ethernet"
                trailing: Net.primary.type === "ethernet" ? Lang.tr("Connected") : ""
                clickable: false
            }
            SectionLabel {
                visible: !Net.wifiHw
                text: Lang.tr("VPN")
                Layout.leftMargin: 6
                Layout.topMargin: 10
                Layout.bottomMargin: 6
            }
            Repeater {
                model: !Net.wifiHw ? Net.vpns : []
                delegate: ListRow {
                    required property var modelData
                    Layout.fillWidth: true
                    icon: "globe-lock"
                    text: modelData.name
                    selected: modelData.active
                    trailing: modelData.kind
                    onClicked: modelData.active ? Net.vpnDown(modelData.uuid) : Net.vpnUp(modelData.uuid)
                }
            }
            Repeater {
                model: !Net.wifiHw ? Net.openvpn : []
                delegate: ListRow {
                    required property var modelData
                    Layout.fillWidth: true
                    icon: Net.connecting === modelData.config ? "loader-circle" : "globe-lock"
                    text: modelData.name
                    selected: modelData.active
                    trailing: modelData.active ? (modelData.ip || Lang.tr("Connecting…")) : "OpenVPN"
                    onClicked: modelData.active ? Net.ovpnDown() : Net.ovpnUp(modelData.config)
                }
            }
            Repeater {
                model: !Net.wifiHw ? Net.tunnels : []
                delegate: ListRow {
                    required property var modelData
                    Layout.fillWidth: true
                    icon: "link"
                    text: modelData.name
                    trailing: modelData.ip
                    clickable: false
                }
            }
            Txt {
                visible: !Net.wifiHw && !Net.hasProfiles && Net.tunnels.length === 0
                text: Lang.tr("No VPN profiles in NetworkManager")
                color: Theme.textFaint
                font.pixelSize: 11
                Layout.leftMargin: 6
            }
        }
    }

    component Tile: Rectangle {
        id: tile
        property string icon
        property string label
        property string sub
        property bool on
        signal clicked
        Layout.fillWidth: true
        implicitHeight: 54
        radius: 12
        color: on ? Theme.alpha(Theme.accent, 0.10) : tm.containsMouse ? Theme.hover : Theme.card
        border.width: 1
        border.color: on ? Theme.alpha(Theme.accent, 0.22) : Theme.cardBorder
        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 8
            spacing: 10
            Rectangle {
                implicitWidth: 32
                implicitHeight: 32
                radius: 9
                color: tile.on ? Theme.accent : Theme.track
                Icon {
                    anchors.centerIn: parent
                    name: tile.icon
                    size: 15
                    color: tile.on ? Theme.onAccent : Theme.text
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Txt {
                    Layout.fillWidth: true
                    text: tile.label
                    font.weight: Font.DemiBold
                }
                Txt {
                    Layout.fillWidth: true
                    text: tile.sub
                    font.pixelSize: 10
                    color: Theme.textDim
                }
            }
        }
        MouseArea {
            id: tm
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }
}
