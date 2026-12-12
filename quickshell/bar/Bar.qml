import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.components

// The bar: floating pills at the top of each monitor.
PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight + Theme.barMargin
    exclusiveZone: Theme.barHeight + Theme.barMargin
    color: "transparent"
    WlrLayershell.namespace: "capshell-bar"
    WlrLayershell.layer: WlrLayer.Top

    readonly property var monitor: Hyprland.monitorFor(modelData)

    function pop(name, item, extra) {
        Popups.toggle(name, item, bar.modelData, extra);
    }
    function isOpen(name, extra) {
        return Popups.current === name && Popups.screen === bar.modelData && (extra === undefined || (name === "dashboard" ? Popups.tab === extra : Popups.msgApp === extra));
    }

    // Caffeine: holds hypridle off while enabled
    IdleInhibitor {
        window: bar
        enabled: Sys.caffeine
    }

    Item {
        anchors.fill: parent
        anchors.topMargin: Theme.barMargin
        anchors.leftMargin: Theme.barMargin + 2
        anchors.rightMargin: Theme.barMargin + 2

        // ---------------- left
        RowLayout {
            anchors.left: parent.left
            spacing: 8

            Pill {
                padding: 4
                spacing: 2
                PillButton {
                    id: archBtn
                    icon: "arch"
                    iconSize: 15
                    iconColor: Theme.accent
                    active: bar.isOpen("hyde") && Popups.anchorItem === archBtn
                    onClicked: bar.pop("hyde", archBtn)
                    onRightClicked: Config.run(Config.get("commands.launcher"))
                }
                Rectangle {
                    implicitWidth: 1
                    implicitHeight: 14
                    color: Theme.pillBorder
                    Layout.leftMargin: 3
                    Layout.rightMargin: 3
                }
                Workspaces {
                    monitor: bar.monitor
                }
            }

            WindowTitle {}
        }

        // ---------------- center
        Pill {
            id: clockPill
            anchors.horizontalCenter: parent.horizontalCenter
            padding: 4
            PillButton {
                id: clockBtn
                hpad: 12
                active: bar.isOpen("dashboard", "overview")
                onClicked: bar.pop("dashboard", clockPill, "overview")
                Component.onCompleted: Popups.registerAnchor(bar.modelData, "dashboard", clockPill)
                Txt {
                    text: Lang.locale.toString(clock.date, Lang.code === "pt" ? "ddd, d 'de' MMM" : "ddd d MMM").replace(".", "")
                    color: Theme.textDim
                    font.pixelSize: 12
                }
                Rectangle {
                    implicitWidth: 3
                    implicitHeight: 3
                    radius: 2
                    color: Theme.textDim
                }
                Txt {
                    text: Qt.formatTime(clock.date, Config.clock24h ? (Config.showSeconds ? "HH:mm:ss" : "HH:mm") : (Config.showSeconds ? "h:mm:ss AP" : "h:mm AP"))
                    mono: true
                    font.weight: Font.DemiBold
                    font.pixelSize: 13
                    color: clockBtn.active ? Theme.accent : Theme.text
                }
            }
        }

        // ---------------- right
        RowLayout {
            anchors.right: parent.right
            spacing: 8

            MediaPill {
                bar: bar
            }

            Tray {
                bar: bar
            }

            MessengerPill {
                bar: bar
            }

            Pill {
                padding: 4
                spacing: 1
                PillButton {
                    id: weatherBtn
                    visible: Weather.ok
                    icon: Weather.icon(Weather.current.code, Weather.current.is_day)
                    text: (Weather.current.temp ?? "") + "°"
                    mono: true
                    iconSize: 15
                    active: bar.isOpen("dashboard", "weather")
                    onClicked: bar.pop("dashboard", weatherBtn, "weather")
                }
                PillButton {
                    id: cpuBtn
                    icon: "cpu"
                    text: Math.round(Stats.cpu) + "%"
                    mono: true
                    iconSize: 15
                    active: bar.isOpen("dashboard", "performance")
                    onClicked: bar.pop("dashboard", cpuBtn, "performance")
                    onRightClicked: Config.run(Config.get("commands.systemMonitor"))
                }
                Rectangle {
                    implicitWidth: 1
                    implicitHeight: 14
                    color: Theme.pillBorder
                    Layout.leftMargin: 3
                    Layout.rightMargin: 3
                }
                PillButton {
                    id: netBtn
                    icon: Net.icon
                    active: bar.isOpen("network")
                    iconColor: active ? Theme.accent : Net.primary.type === "none" ? Theme.textFaint : Theme.text
                    onClicked: bar.pop("network", netBtn)
                    onRightClicked: Config.run(Config.get("commands.networkSettings"))
                    Component.onCompleted: Popups.registerAnchor(bar.modelData, "network", netBtn)
                }
                PillButton {
                    id: vpnBtn
                    icon: "globe-lock"
                    active: bar.isOpen("vpn")
                    iconColor: active || Net.vpnActive ? Theme.accent : Theme.textDim
                    onClicked: bar.pop("vpn", vpnBtn)
                    Component.onCompleted: Popups.registerAnchor(bar.modelData, "vpn", vpnBtn)
                }
                PillButton {
                    id: btBtn
                    icon: Bt.enabled ? (Bt.connectedCount > 0 ? "bluetooth-connected" : "bluetooth") : "bluetooth-off"
                    active: bar.isOpen("bluetooth")
                    iconColor: active ? Theme.accent : Bt.enabled ? Theme.text : Theme.textFaint
                    onClicked: bar.pop("bluetooth", btBtn)
                    onRightClicked: Config.run(Config.get("commands.bluetoothSettings"))
                    Component.onCompleted: Popups.registerAnchor(bar.modelData, "bluetooth", btBtn)
                }
                PillButton {
                    id: soundBtn
                    icon: Audio.icon
                    active: bar.isOpen("sound")
                    iconColor: active ? Theme.accent : Audio.muted ? Theme.textFaint : Theme.text
                    onClicked: bar.pop("sound", soundBtn)
                    onMiddleClicked: Audio.toggleMute()
                    onRightClicked: Config.run(Config.get("commands.soundSettings"))
                    onWheel: dy => Audio.setVolume(Audio.volume + (dy > 0 ? 0.05 : -0.05))
                    Component.onCompleted: Popups.registerAnchor(bar.modelData, "sound", soundBtn)
                }
            }

            Pill {
                padding: 4
                spacing: 1
                PillButton {
                    id: setBtn
                    icon: "settings"
                    active: bar.isOpen("dashboard", "settings")
                    onClicked: bar.pop("dashboard", setBtn, "settings")
                }
                PillButton {
                    id: menuBtn
                    icon: "menu"
                    active: bar.isOpen("hyde") && Popups.anchorItem === menuBtn
                    onClicked: bar.pop("hyde", menuBtn)
                    onRightClicked: Config.run(Config.get("commands.launcher"))
                    Component.onCompleted: Popups.registerAnchor(bar.modelData, "hyde", menuBtn)
                }
                PillButton {
                    icon: "power"
                    onClicked: {
                        Popups.close();
                        Config.run(Config.get("commands.power"));
                    }
                    onRightClicked: {
                        Popups.close();
                        Config.run(Config.get("commands.powerAlt"));
                    }
                }
            }
        }
    }

    SystemClock {
        id: clock
        precision: Config.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }
}
