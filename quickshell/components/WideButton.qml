import QtQuick
import QtQuick.Layouts
import qs.services

// Wide footer button of the popups ("Network settings", "Open Discord").
Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    signal clicked
    implicitHeight: 34
    radius: 9
    color: mouse.containsMouse ? Qt.lighter(Theme.card, 1.6) : Theme.card
    border.width: 1
    border.color: Theme.cardBorder
    RowLayout {
        anchors.centerIn: parent
        spacing: 8
        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: 14
            color: Theme.text
        }
        Txt {
            text: root.text
            font.weight: Font.DemiBold
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
