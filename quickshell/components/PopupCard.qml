import QtQuick
import QtQuick.Layouts
import qs.services

// Moldura dos popups: fundo translucido arredondado + animacao de abrir/fechar.
Rectangle {
    id: root
    property bool open: true
    property bool ready: false
    property int padding: 12
    default property alias content: col.data
    property alias spacing: col.spacing

    implicitWidth: 300
    implicitHeight: col.implicitHeight + padding * 2
    radius: Theme.radiusLg
    color: Theme.panel
    border.width: 1
    border.color: Theme.panelBorder

    opacity: ready && open ? 1 : 0
    transform: Translate {
        y: root.ready && root.open ? 0 : -8
        Behavior on y {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: 160
        }
    }
    Component.onCompleted: ready = true

    // engole cliques para nao fechar ao clicar dentro
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    ColumnLayout {
        id: col
        x: root.padding
        y: root.padding
        width: root.width - root.padding * 2
        spacing: 8
    }
}
