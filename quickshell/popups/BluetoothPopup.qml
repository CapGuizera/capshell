import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

PopupCard {
    id: root
    implicitWidth: 300

    PopupHeader {
        icon: "bluetooth"
        title: Lang.tr("Bluetooth")
        checked: Bt.enabled
        onToggled: Bt.setEnabled(!Bt.enabled)
    }
    SectionLabel {
        text: Lang.tr("Devices")
        Layout.leftMargin: 4
        Layout.topMargin: 2
    }
    Txt {
        visible: !Bt.enabled || Bt.devices.length === 0
        text: Bt.enabled ? Lang.tr("No paired devices") : Lang.tr("Bluetooth is off")
        color: Theme.textFaint
        font.pixelSize: 11
        Layout.leftMargin: 4
    }
    Repeater {
        model: Bt.enabled ? Bt.devices : []
        delegate: ListRow {
            required property var modelData
            Layout.fillWidth: true
            icon: Bt.icon(modelData)
            text: modelData.name
            selected: modelData.connected
            trailing: modelData.connected ? Lang.tr("Connected") + (modelData.batteryAvailable ? " • " + Math.round(modelData.battery * 100) + "%" : "") : Lang.tr("Paired")
            onClicked: Bt.toggleDevice(modelData)
        }
    }
    WideButton {
        Layout.fillWidth: true
        Layout.topMargin: 2
        icon: "settings"
        text: Lang.tr("Bluetooth settings")
        onClicked: {
            Popups.close();
            Config.run(Config.get("commands.bluetoothSettings"));
        }
    }
}
