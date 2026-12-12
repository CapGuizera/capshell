import QtQuick
import QtQuick.Shapes
import qs.services
import qs.components

// Arc gauge (270 degrees) with the value in the middle.
Item {
    id: root
    property real value: 0          // 0..1
    property string text: ""
    property string label: ""
    property string cornerValue: ""
    property string cornerLabel: ""
    property real thickness: 9
    property int textSize: 26

    implicitWidth: 150
    implicitHeight: 150

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.track
            strokeWidth: root.thickness
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - root.thickness
                radiusY: root.height / 2 - root.thickness
                startAngle: 135
                sweepAngle: 270
            }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.accent
            strokeWidth: root.thickness
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - root.thickness
                radiusY: root.height / 2 - root.thickness
                startAngle: 135
                sweepAngle: Math.max(0.5, 270 * Math.max(0, Math.min(1, root.value)))
                Behavior on sweepAngle {
                    NumberAnimation {
                        duration: 500
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
    Column {
        anchors.centerIn: parent
        spacing: 2
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.text
            font.pixelSize: root.textSize
            font.weight: Font.Bold
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
            font.pixelSize: 10
            color: Theme.textDim
        }
    }
    Column {
        visible: root.cornerValue !== ""
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: -4
        anchors.bottomMargin: 6
        Txt {
            anchors.right: parent.right
            text: root.cornerValue
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        Txt {
            anchors.right: parent.right
            text: root.cornerLabel
            font.pixelSize: 9
            color: Theme.textDim
        }
    }
}
