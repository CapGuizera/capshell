import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Musica tocando: fonte + titulo + play/pause, com linha de progresso embaixo.
Pill {
    id: root
    property var bar
    visible: Media.active
    padding: 4
    spacing: 4
    clip: true

    PillButton {
        id: btn
        icon: Media.sourceIcon
        iconColor: Theme.accent
        text: Media.title
        bold: true
        hpad: 8
        active: root.bar.isOpen("dashboard", "media")
        textColor: Theme.text
        onClicked: root.bar.pop("dashboard", root, "media")
        onMiddleClicked: Media.toggle()
        onWheel: dy => dy > 0 ? Media.previous() : Media.next()
        Layout.maximumWidth: 230
        Component.onCompleted: Popups.registerAnchor(root.bar.modelData, "media", root)
    }
    Rectangle {
        implicitWidth: 24
        implicitHeight: 22
        radius: 6
        color: playMouse.containsMouse ? Theme.alpha(Theme.accent, 0.3) : Theme.alpha(Theme.accent, 0.18)
        Icon {
            anchors.centerIn: parent
            name: Media.playing ? "pause" : "play"
            size: 12
            stroke: 2.6
            color: Theme.accent
        }
        MouseArea {
            id: playMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Media.toggle()
        }
    }

    // linha de progresso (ou animacao indeterminada quando o player nao informa a duracao)
    Item {
        parent: root
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        height: 2
        Rectangle {
            visible: Media.progress >= 0
            width: parent.width * Math.max(0, Media.progress)
            height: 2
            radius: 1
            color: Theme.accent
        }
        Rectangle {
            id: indet
            visible: Media.progress < 0 && Media.playing
            width: parent.width * 0.28
            height: 2
            radius: 1
            color: Theme.alpha(Theme.accent, 0.75)
            SequentialAnimation on x {
                running: indet.visible
                loops: Animation.Infinite
                NumberAnimation {
                    from: 0
                    to: indet.parent.width - indet.width
                    duration: 2600
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    to: 0
                    duration: 2600
                    easing.type: Easing.InOutSine
                }
            }
        }
    }
}
