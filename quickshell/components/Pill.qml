import QtQuick
import QtQuick.Layouts
import qs.services

// Pilula da barra: fundo translucido, borda fina, conteudo em linha.
Rectangle {
    id: root
    default property alias content: row.data
    property int padding: 6
    property alias spacing: row.spacing

    implicitHeight: Theme.barHeight
    implicitWidth: row.implicitWidth + padding * 2
    radius: Theme.radius
    color: Theme.pill
    border.width: 1
    border.color: Theme.pillBorder

    RowLayout {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: root.padding
        spacing: 4
    }
}
