import QtQuick
import QtQuick.Layouts
import qs.services

// Botao dentro da pilula: icone e/ou texto, fundo no hover, estado "ativo".
Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property bool bold: false
    property bool mono: false
    property bool active: false
    property color iconColor: active ? Theme.accent : Theme.text
    property color textColor: active ? Theme.accent : Theme.text
    property int iconSize: 15
    property int hpad: text ? 8 : 6
    property alias hovered: mouse.containsMouse
    property alias spacing: row.spacing
    default property alias extra: row.data
    signal clicked
    signal rightClicked
    signal middleClicked
    signal wheel(int dy)

    implicitHeight: Theme.barHeight - 10
    implicitWidth: Math.max(implicitHeight, row.implicitWidth + hpad * 2)
    radius: 7
    color: active ? Theme.selected : mouse.containsMouse ? Theme.hover : "transparent"
    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: root.iconSize
            color: root.iconColor
        }
        Txt {
            visible: root.text !== ""
            text: root.text
            mono: root.mono
            color: root.textColor
            font.weight: root.bold ? Font.DemiBold : Font.Medium
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: e => {
            if (e.button === Qt.RightButton)
                root.rightClicked();
            else if (e.button === Qt.MiddleButton)
                root.middleClicked();
            else
                root.clicked();
        }
        onWheel: e => root.wheel(e.angleDelta.y)
    }
}
