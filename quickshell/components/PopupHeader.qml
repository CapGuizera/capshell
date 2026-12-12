import QtQuick
import QtQuick.Layouts
import qs.services

// Cabecalho dos popups pequenos: icone + titulo ... [extra] [interruptor]
RowLayout {
    id: root
    property string icon: ""
    property string iconFill: ""
    property string title: ""
    property bool showToggle: true
    property bool checked: false
    default property alias extra: slot.data
    signal toggled
    spacing: 10
    Layout.fillWidth: true
    Layout.leftMargin: 4
    Layout.rightMargin: 2
    Icon {
        name: root.icon
        size: 16
        color: Theme.accent
    }
    Txt {
        Layout.fillWidth: true
        text: root.title
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }
    RowLayout {
        id: slot
        spacing: 6
    }
    Toggle {
        visible: root.showToggle
        checked: root.checked
        onToggled: root.toggled()
    }
}
