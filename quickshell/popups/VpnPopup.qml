import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// VPN: perfis do NetworkManager (liga/desliga) + tuneis de fora do NM (so leitura).
PopupCard {
    id: root
    implicitWidth: 300

    function profileIcon(name) {
        const n = name.toLowerCase();
        if (/home|casa/.test(n))
            return "house";
        if (/office|work|trabalho|corp|empresa/.test(n))
            return "briefcase";
        if (/htb|hack|lab|thm|ctf/.test(n))
            return "terminal";
        return "globe";
    }

    PopupHeader {
        icon: "globe-lock"
        title: Lang.tr("VPN")
        showToggle: Net.vpns.length > 0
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
                    text: (Net.activeVpn?.ip ?? "") + "  ·  " + Net.duration(Net.activeVpn?.uuid ?? "")
                    mono: true
                    font.pixelSize: 11
                    color: Theme.textDim
                }
            }
        }
    }

    SectionLabel {
        text: Lang.tr("Profiles")
        Layout.leftMargin: 4
        Layout.topMargin: 2
    }
    Txt {
        visible: Net.vpns.length === 0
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
