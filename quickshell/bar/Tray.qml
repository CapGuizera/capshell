import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.services
import qs.components

// Bandeja do sistema (nm-applet, Discord, udiskie...) recolhida atras de uma setinha.
Pill {
    id: root
    property var bar
    property bool expanded: false
    visible: Config.tray && SystemTray.items.values.length > 0
    padding: 4
    spacing: 2

    Repeater {
        model: root.expanded ? SystemTray.items : []
        delegate: Rectangle {
            id: trayItem
            required property var modelData
            implicitWidth: 26
            implicitHeight: 24
            radius: 7
            color: m.containsMouse ? Theme.hover : "transparent"
            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: trayItem.modelData.icon
            }
            QsMenuAnchor {
                id: menu
                menu: trayItem.modelData.menu
                anchor.window: root.bar
                anchor.rect.x: trayItem.mapToItem(null, 0, 0).x
                anchor.rect.y: root.bar.height
                anchor.rect.width: trayItem.width
                anchor.rect.height: 1
            }
            MouseArea {
                id: m
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: e => {
                    const it = trayItem.modelData;
                    if (e.button === Qt.MiddleButton)
                        it.secondaryActivate();
                    else if (e.button === Qt.RightButton || it.onlyMenu) {
                        if (it.hasMenu)
                            menu.open();
                    } else
                        it.activate();
                }
                onWheel: e => trayItem.modelData.scroll(e.angleDelta.y, false)
            }
        }
    }

    PillButton {
        icon: root.expanded ? "chevron-right" : "chevron-left"
        iconSize: 14
        iconColor: Theme.textDim
        implicitWidth: 22
        onClicked: root.expanded = !root.expanded
    }
}
