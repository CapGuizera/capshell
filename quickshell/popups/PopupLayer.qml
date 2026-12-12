import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.dashboard

// Camada transparente abaixo da barra onde os popups aparecem. Clicar fora fecha.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    // respeita a zona da barra: o painel comeca logo abaixo dela
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "capshell-popup"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    readonly property bool mine: Popups.current !== "" && Popups.screen === modelData
    property string shown: ""
    property bool open: false
    visible: shown !== ""

    function sync() {
        if (mine) {
            hideTimer.stop();
            shown = Popups.current;
            open = true;
        } else if (open) {
            open = false;
            hideTimer.restart();
        }
    }
    onMineChanged: sync()
    Connections {
        target: Popups
        function onCurrentChanged() {
            win.sync();
        }
    }
    Timer {
        id: hideTimer
        interval: 170
        onTriggered: if (!win.open)
            win.shown = ""
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: Popups.close()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Popups.close()

        Loader {
            id: loader
            readonly property real wantX: {
                if (!item)
                    return 0;
                if (win.shown === "dashboard")
                    return (win.width - item.width) / 2;
                return Math.max(10, Math.min(win.width - item.width - 10, Popups.anchorX - item.width / 2));
            }
            x: wantX
            y: 6
            active: win.shown !== ""
            sourceComponent: {
                switch (win.shown) {
                case "dashboard":
                    return dashboard;
                case "network":
                    return network;
                case "vpn":
                    return vpn;
                case "bluetooth":
                    return bluetooth;
                case "sound":
                    return sound;
                case "messages":
                    return messages;
                case "hyde":
                    return hyde;
                }
                return null;
            }
        }
    }

    Component {
        id: dashboard
        Dashboard {
            open: win.open
        }
    }
    Component {
        id: network
        NetworkPopup {
            open: win.open
        }
    }
    Component {
        id: vpn
        VpnPopup {
            open: win.open
        }
    }
    Component {
        id: bluetooth
        BluetoothPopup {
            open: win.open
        }
    }
    Component {
        id: sound
        SoundPopup {
            open: win.open
        }
    }
    Component {
        id: messages
        MessagesPopup {
            open: win.open
        }
    }
    Component {
        id: hyde
        HydeMenu {
            open: win.open
        }
    }
}
