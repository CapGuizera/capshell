import QtQuick
import QtQuick.Effects
import qs.services
import qs.components

// Album art with rounded corners (or a placeholder when there is no cover).
Item {
    id: root
    property real radius: 12
    property bool circle: false
    readonly property bool hasArt: img.status === Image.Ready

    // first candidate that loads wins (HD YouTube thumbnail, then the player's own cover)
    property int candidate: 0
    readonly property var candidates: Media.artCandidates
    onCandidatesChanged: candidate = 0

    Image {
        id: img
        anchors.fill: parent
        source: root.candidates[root.candidate] ?? ""
        onStatusChanged: if (status === Image.Error && root.candidate < root.candidates.length - 1)
            root.candidate++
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
