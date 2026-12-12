import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import qs.services
import qs.components

// System tray (nm-applet, Discord, udiskie...) collapsed behind a chevron.
Pill {
    id: root
    property var bar
    property bool expanded: false
    visible: Config.tray && SystemTray.items.values.length > 0
    padding: 4
    spacing: 2

    // Clicking an app's tray icon asks the app to show its window, but an app that is
    // already open on another workspace only asks Hyprland for focus, which is ignored
    // by default. So also bring its window up ourselves (tray id "discord_status_icon_1"
    // -> window "discord").
    function raiseApp(item) {
        const key = ((item.id || item.title || "") + "").toLowerCase().split(/[^a-z0-9]/)[0];
        if (key.length < 3)
            return;
        const t = ToplevelManager.toplevels.values.find(w => (w.appId || "").toLowerCase().indexOf(key) === 0);
        if (t)
            t.activate();
    }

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
                    } else {
                        it.activate();
                        root.raiseApp(it);
                    }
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
