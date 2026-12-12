import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.services
import qs.components

// Workspaces 1..N (sempre visiveis) + qualquer outra ocupada.
RowLayout {
    id: root
    property var monitor: null
    spacing: 2

    readonly property int activeId: monitor?.activeWorkspace?.id ?? Hyprland.focusedWorkspace?.id ?? 1
    readonly property var wsList: Hyprland.workspaces.values
    readonly property var ids: {
        const s = new Set();
        for (let i = 1; i <= Config.workspaces; i++)
            s.add(i);
        for (const w of wsList)
            if (w.id > 0)
                s.add(w.id);
        if (activeId > 0)
            s.add(activeId);
        return Array.from(s).sort((a, b) => a - b);
    }
    function occupied(id) {
        const w = wsList.find(x => x.id === id);
        return !!w && (w.toplevels?.values?.length ?? 0) > 0;
    }

    Repeater {
        model: root.ids
        delegate: Rectangle {
            required property int modelData
            readonly property bool isActive: modelData === root.activeId
            implicitWidth: isActive ? 32 : 22
            implicitHeight: 22
            radius: 7
            color: isActive ? Theme.accent : mouse.containsMouse ? Theme.hover : "transparent"
            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
            Txt {
                anchors.centerIn: parent
                text: modelData
                mono: true
                font.pixelSize: 12
                font.weight: isActive ? Font.Bold : Font.Medium
                color: isActive ? Theme.onAccent : root.occupied(modelData) ? Theme.text : Theme.textFaint
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hypr.workspace(modelData)
            }
        }
    }

    // rolar o mouse em cima troca de workspace
    WheelHandler {
        target: null
        onWheel: e => Hypr.workspace(e.angleDelta.y > 0 ? "e-1" : "e+1")
    }
}
