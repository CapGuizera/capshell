import QtQuick
import qs.services

// Barra de progresso fina (so exibicao).
Rectangle {
    id: root
    property real value: 0
    property color fill: Theme.accent
    implicitHeight: 4
    radius: height / 2
    color: Theme.track
    Rectangle {
        width: Math.max(root.height, parent.width * Math.max(0, Math.min(1, root.value)))
        height: parent.height
        radius: parent.radius
        color: root.fill
        visible: root.value > 0
        Behavior on width {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }
    }
}
