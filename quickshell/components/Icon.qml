import QtQuick
import qs.services
import "Icons.js" as Icons

// Vector icon (Lucide / Simple Icons) painted in the requested color.
Item {
    id: root
    property string name: "circle"
    property color color: Theme.text
    property real size: 16
    property real stroke: 2

    implicitWidth: size
    implicitHeight: size

    Image {
        anchors.fill: parent
        sourceSize: Qt.size(Math.ceil(root.size * 2), Math.ceil(root.size * 2))
        smooth: true
        mipmap: true
        asynchronous: false
        opacity: root.color.a
        source: Icons.uri(root.name, root.color, root.stroke)
    }
}
