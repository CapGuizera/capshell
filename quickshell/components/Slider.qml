import QtQuick
import QtQuick.Layouts
import qs.services

// Slider horizontal com icone e porcentagem: [icone] ======o----- 51%
Item {
    id: root
    property real value: 0
    property string icon: ""
    property bool showValue: true
    property bool muted: false
    signal moved(real v)
    signal iconClicked

    implicitHeight: 24
    implicitWidth: 200

    RowLayout {
        anchors.fill: parent
        spacing: 12
        Item {
            visible: root.icon !== ""
            implicitWidth: 16
            implicitHeight: 16
            Icon {
                anchors.centerIn: parent
                name: root.icon
                size: 15
                color: root.muted ? Theme.textFaint : Theme.textDim
            }
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: root.iconClicked()
            }
        }
        Item {
            id: track
            Layout.fillWidth: true
            implicitHeight: 16
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 5
                radius: 3
                color: Theme.track
                Rectangle {
                    width: Math.max(5, parent.width * Math.min(1, root.value))
                    height: parent.height
                    radius: 3
                    color: root.muted ? Theme.textFaint : Theme.accent
                }
            }
            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -6
                anchors.bottomMargin: -6
                cursorShape: Qt.PointingHandCursor
                function set(x) {
                    root.moved(Math.max(0, Math.min(1, x / track.width)));
                }
                onPressed: e => set(e.x)
                onPositionChanged: e => {
                    if (pressed)
                        set(e.x);
                }
                onWheel: e => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
            }
        }
        Txt {
            visible: root.showValue
            Layout.preferredWidth: 34
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.value * 100) + "%"
            mono: true
            font.pixelSize: 11
            color: Theme.textDim
        }
    }
}
