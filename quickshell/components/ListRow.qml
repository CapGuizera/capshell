import QtQuick
import QtQuick.Layouts
import qs.services

// Linha clicavel de lista (redes, dispositivos, saidas de audio...).
Rectangle {
    id: root
    property string icon: ""
    property string iconFill: ""     // icone de marca (preenchido) em vez de traco
    property string text: ""
    property string sub: ""
    property string trailing: ""
    property string trailingIcon: ""
    property bool selected: false
    property bool dim: false
    property bool clickable: true
    default property alias extra: row.data
    signal clicked

    implicitHeight: sub ? 42 : 34
    radius: 9
    color: selected ? Theme.selected : mouse.containsMouse && clickable ? Theme.hover : "transparent"
    Behavior on color {
        ColorAnimation {
            duration: 110
        }
    }

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 10
        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: 15
            color: root.selected ? Theme.accent : root.dim ? Theme.textFaint : Theme.text
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Txt {
                Layout.fillWidth: true
                text: root.text
                font.weight: root.selected ? Font.DemiBold : Font.Normal
                color: root.selected ? Theme.accent : root.dim ? Theme.textDim : Theme.text
            }
            Txt {
                visible: root.sub !== ""
                Layout.fillWidth: true
                text: root.sub
                font.pixelSize: 11
                color: Theme.textDim
            }
        }
        Txt {
            visible: root.trailing !== ""
            text: root.trailing
            font.pixelSize: 11
            color: Theme.textDim
        }
        Icon {
            visible: root.trailingIcon !== ""
            name: root.trailingIcon
            size: 12
            color: Theme.textFaint
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.clickable
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        z: -1
    }
}
