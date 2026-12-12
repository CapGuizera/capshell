import QtQuick
import QtQuick.Effects
import qs.services
import qs.components

// Capa do album com cantos arredondados (ou um quadro tracejado quando nao ha capa).
Item {
    id: root
    property real radius: 12
    property bool circle: false
    readonly property bool hasArt: img.status === Image.Ready

    Image {
        id: img
        anchors.fill: parent
        source: Media.artUrl
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
        sourceSize: Qt.size(root.width * 2, root.height * 2)
    }
    Rectangle {
        id: mask
        anchors.fill: parent
        radius: root.circle ? width / 2 : root.radius
        visible: false
        layer.enabled: true
    }
    MultiEffect {
        anchors.fill: parent
        source: img
        visible: root.hasArt
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }
    Rectangle {
        visible: !root.hasArt
        anchors.fill: parent
        radius: root.circle ? width / 2 : root.radius
        color: Theme.card
        border.width: 1
        border.color: Theme.alpha(Theme.text, 0.14)
        Column {
            anchors.centerIn: parent
            spacing: 6
            visible: !root.circle
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "image"
                size: 22
                color: Theme.textDim
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Lang.tr("album art")
                font.pixelSize: 11
                color: Theme.textDim
            }
        }
    }
}
