import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// VPN: NetworkManager profiles and OpenVPN profiles (CapVPN list) can be switched;
// other tunnels (ZeroTier, Tailscale...) are listed read-only.
PopupCard {
    id: root
    implicitWidth: 300

    function profileIcon(name) {
        const n = name.toLowerCase();
        if (/home|casa/.test(n))
            return "house";
        if (/office|work|trabalho|corp|empresa/.test(n))
            return "briefcase";
        if (/machine|server|vps|box/.test(n))
            return "server";
        if (/htb|hack|lab|thm|ctf/.test(n))
            return "terminal";
        return "globe";
    }

    PopupHeader {
        icon: "globe-lock"
        title: Lang.tr("VPN")
        showToggle: Net.hasProfiles
        checked: Net.activeVpn !== null
        onToggled: Net.vpnToggleAll(Net.activeVpn === null)
    }

    Card {
        visible: Net.activeVpn !== null
        Layout.fillWidth: true
        implicitHeight: 52
        color: Theme.selected
        border.color: Theme.alpha(Theme.accent, 0.18)
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12
            Icon {
                name: "shield-check"
                size: 18
                color: Theme.accent
            }
            ColumnLayout {
                spacing: 1
                Layout.fillWidth: true
                Txt {
                    Layout.fillWidth: true
                    text: Lang.tr("Connected") + " • " + (Net.activeVpn?.name ?? "")
                    font.weight: Font.DemiBold
                }
                Txt {
                    Layout.fillWidth: true
                    text: (Net.activeVpn?.ip || Lang.tr("Connecting…")) + (Net.activeVpn?.ip ? "  ·  " + Net.duration(Net.activeVpn?.uuid ?? "") : "")
                    mono: true
                    font.pixelSize: 11
                    color: Theme.textDim
                }
            }
        }
    }

    // sudo password, asked inside the popup (OpenVPN profiles)
    Card {
        id: auth
        visible: Net.authFor !== ""
        Layout.fillWidth: true
        implicitHeight: authCol.implicitHeight + 24
        color: Theme.alpha(Theme.accent, 0.07)
        border.color: Net.authFailed ? Theme.alpha(Theme.bad, 0.45) : Theme.alpha(Theme.accent, 0.25)
        readonly property var target: Net.openvpn.find(p => p.config === Net.authFor) ?? null
        onVisibleChanged: if (visible)
            Qt.callLater(() => pass.focusField())

        ColumnLayout {
            id: authCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 10
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Rectangle {
                    implicitWidth: 32
                    implicitHeight: 32
                    radius: 10
                    color: Net.authFailed ? Theme.alpha(Theme.bad, 0.18) : Theme.alpha(Theme.accent, 0.18)
                    Icon {
                        anchors.centerIn: parent
                        name: "lock-keyhole"
                        size: 15
                        color: Net.authFailed ? Theme.bad : Theme.accent
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Txt {
                        Layout.fillWidth: true
                        text: Lang.tr("Administrator password")
                        font.weight: Font.DemiBold
                    }
                    Txt {
                        Layout.fillWidth: true
                        text: Net.authFailed ? Lang.tr("Wrong password, try again")
                            : Net.authFor === "__down" ? Lang.tr("To disconnect the VPN")
                            : Lang.tr("To connect") + " " + (auth.target?.name ?? "")
                        font.pixelSize: 11
                        color: Net.authFailed ? Theme.bad : Theme.textDim
                    }
                }
                // close
                Rectangle {
                    implicitWidth: 24
                    implicitHeight: 24
                    radius: 7
                    color: xm.containsMouse ? Theme.hover : "transparent"
                    Icon {
                        anchors.centerIn: parent
                        name: "x"
                        size: 13
                        color: Theme.textDim
                    }
                    MouseArea {
                        id: xm
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Net.cancelAuth()
                    }
                }
            }
            PasswordField {
                id: pass
                Layout.fillWidth: true
                buttonText: Net.authFor === "__down" ? Lang.tr("Disconnect") : Lang.tr("Connect")
                busy: Net.connecting !== "" && Net.connecting === Net.authFor
                failed: Net.authFailed
                onSubmitted: t => Net.submitPassword(t)
                onCancelled: Net.cancelAuth()
            }
        }
    }

    SectionLabel {
        visible: Net.vpns.length > 0 || Net.openvpn.length === 0
        text: Lang.tr("Profiles")
        Layout.leftMargin: 4
        Layout.topMargin: 2
    }
    Txt {
        visible: !Net.hasProfiles
        text: Lang.tr("No VPN profiles in NetworkManager")
        color: Theme.textFaint
        font.pixelSize: 11
        Layout.leftMargin: 4
    }
    Repeater {
        model: Net.vpns
        delegate: ListRow {
            required property var modelData
            Layout.fillWidth: true
            icon: root.profileIcon(modelData.name)
            text: modelData.name
            selected: modelData.active
            trailing: Net.connecting === modelData.uuid ? Lang.tr("Connecting…") : modelData.kind
            onClicked: modelData.active ? Net.vpnDown(modelData.uuid) : Net.vpnUp(modelData.uuid)
        }
    }

    SectionLabel {
        visible: Net.openvpn.length > 0
        text: "OpenVPN"
        Layout.leftMargin: 4
        Layout.topMargin: 2
    }
    Repeater {
        model: Net.openvpn
        delegate: ListRow {
            required property var modelData
            readonly property bool busy: Net.connecting === modelData.config
            Layout.fillWidth: true
            icon: busy ? "loader-circle" : root.profileIcon(modelData.name)
            text: modelData.name
            sub: modelData.active && modelData.ip ? modelData.ip + "  ·  " + Net.duration(modelData.config) : ""
            selected: modelData.active
            trailing: busy || (modelData.active && !modelData.ip) ? Lang.tr("Connecting…") : modelData.active ? Lang.tr("Disconnect") : ""
            onClicked: modelData.active ? Net.ovpnDown() : Net.ovpnUp(modelData.config)
        }
    }

    SectionLabel {
        visible: Net.tunnels.length > 0
        text: Lang.tr("Active tunnels") + " · " + Lang.tr("read only")
        Layout.leftMargin: 4
        Layout.topMargin: 2
    }
    Repeater {
        model: Net.tunnels
        delegate: ListRow {
            required property var modelData
            Layout.fillWidth: true
            clickable: false
            icon: "link"
            text: modelData.name
            sub: Net.duration(modelData.name)
            trailing: modelData.ip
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
        text: Lang.tr("VPN settings")
        onClicked: {
            Popups.close();
            Config.run(Config.get("commands.networkSettings"));
        }
    }
}
