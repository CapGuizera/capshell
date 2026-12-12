import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Network: Wi-Fi list (with inline password) or, without Wi-Fi hardware, the wired connection.
PopupCard {
    id: root
    implicitWidth: 300
    property string asking: ""   // network currently asking for a password

    PopupHeader {
        icon: Net.wifiHw ? "wifi" : "ethernet-port"
        title: Net.wifiHw ? Lang.tr("Wi-Fi") : Lang.tr("Ethernet")
        showToggle: Net.wifiHw
        checked: Net.wifiOn
        onToggled: Net.setWifi(!Net.wifiOn)
    }

    // ---- wired / current connection
    Card {
        visible: Net.primary.type === "ethernet" || !Net.wifiHw
        Layout.fillWidth: true
        implicitHeight: ethCol.implicitHeight + 20
        ColumnLayout {
            id: ethCol
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6
            RowLayout {
                spacing: 10
                Rectangle {
                    implicitWidth: 30
                    implicitHeight: 30
                    radius: 8
                    color: Net.primary.type !== "none" ? Theme.selected : Theme.track
                    Icon {
                        anchors.centerIn: parent
                        name: "ethernet-port"
                        size: 15
                        color: Net.primary.type !== "none" ? Theme.accent : Theme.textDim
                    }
                }
                ColumnLayout {
                    spacing: 1
                    Layout.fillWidth: true
                    Txt {
                        Layout.fillWidth: true
                        text: Net.primary.type === "ethernet" ? Net.primary.name : Lang.tr("Disconnected")
                        font.weight: Font.DemiBold
                    }
                    Txt {
                        Layout.fillWidth: true
                        text: Net.primary.type === "ethernet" ? (Net.primary.ip || "") + (Net.primary.speed > 0 ? "  ·  " + (Net.primary.speed >= 1000 ? (Net.primary.speed / 1000) + " Gb/s" : Net.primary.speed + " Mb/s") : "") : ""
                        mono: true
                        font.pixelSize: 11
                        color: Theme.textDim
                    }
                }
            }
            RowLayout {
                visible: Net.primary.type !== "none"
                Layout.fillWidth: true
                spacing: 14
                Icon {
                    name: "arrow-down"
                    size: 12
                    color: Theme.accent
                }
                Txt {
                    text: Stats.rate(Stats.netRx)
                    mono: true
                    font.pixelSize: 11
                    color: Theme.textDim
                    Layout.leftMargin: -10
                }
                Icon {
                    name: "arrow-up"
                    size: 12
                    color: Theme.accent
                }
                Txt {
                    text: Stats.rate(Stats.netTx)
                    mono: true
                    font.pixelSize: 11
                    color: Theme.textDim
                    Layout.leftMargin: -10
                }
                Item {
                    Layout.fillWidth: true
                }
            }
        }
    }

    // ---- networks Wi-Fi
    SectionLabel {
        visible: Net.wifiHw
        text: Lang.tr("Networks")
        Layout.leftMargin: 4
        Layout.topMargin: 2
    }
    Txt {
        visible: !Net.wifiHw || !Net.wifiOn
        text: Net.wifiHw ? Lang.tr("Wi-Fi is off") : Lang.tr("No Wi-Fi adapter")
        color: Theme.textFaint
        Layout.leftMargin: 4
        font.pixelSize: 11
    }
    Repeater {
        model: Net.wifiHw && Net.wifiOn ? Net.networks : []
        delegate: ColumnLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 4
            ListRow {
                Layout.fillWidth: true
                icon: Net.signalIcon(modelData.signal)
                text: modelData.ssid
                selected: modelData.active
                trailing: Net.connecting === modelData.ssid ? Lang.tr("Connecting…") : modelData.active ? Lang.tr("Connected") : ""
                trailingIcon: modelData.secure ? "lock" : ""
                onClicked: {
                    if (modelData.active)
                        return;
                    if (modelData.secure && !modelData.saved)
                        root.asking = root.asking === modelData.ssid ? "" : modelData.ssid;
                    else
                        Net.connect(modelData.ssid, "");
                }
            }
            RowLayout {
                visible: root.asking === modelData.ssid
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 4
                spacing: 6
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 30
                    radius: 8
                    color: Theme.card
                    border.width: 1
                    border.color: pw.activeFocus ? Theme.accent : Theme.cardBorder
                    TextInput {
                        id: pw
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Theme.text
                        font.family: Theme.sans
                        font.pixelSize: 12
                        clip: true
                        onVisibleChanged: if (visible)
                            forceActiveFocus()
                        onAccepted: {
                            Net.connect(modelData.ssid, text);
                            root.asking = "";
                        }
                        Txt {
                            visible: pw.text === ""
                            text: Lang.tr("Password")
                            color: Theme.textFaint
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
                PillButton {
                    text: Lang.tr("Connect")
                    active: true
                    onClicked: {
                        Net.connect(modelData.ssid, pw.text);
                        root.asking = "";
                    }
                }
            }
        }
    }
    Txt {
        visible: Net.error !== ""
        Layout.fillWidth: true
        Layout.leftMargin: 4
        text: Net.error
        color: Theme.bad
        font.pixelSize: 11
        wrapMode: Text.Wrap
    }

    WideButton {
        Layout.fillWidth: true
        Layout.topMargin: 2
        icon: "settings"
        text: Lang.tr("Network settings")
        onClicked: {
            Popups.close();
            Config.run(Config.get("commands.networkSettings"));
        }
    }
}
