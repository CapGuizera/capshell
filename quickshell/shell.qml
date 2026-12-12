//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services
import qs.bar
import qs.popups

// capshell: barra + paineis para Hyprland/HyDE feitos em Quickshell.
ShellRoot {
    id: root

    readonly property var screensUsed: Config.onlyScreen ? Quickshell.screens.filter(s => s.name === Config.onlyScreen) : Quickshell.screens

    // so para screenshots (CAPSHELL_WALL=imagem): pinta um fundo no monitor de teste
    Variants {
        model: Quickshell.env("CAPSHELL_WALL") ? root.screensUsed : []
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "capshell-demo-wall"
            Image {
                anchors.fill: parent
                source: "file://" + Quickshell.env("CAPSHELL_WALL")
                fillMode: Image.PreserveAspectCrop
            }
        }
    }

    Variants {
        model: root.screensUsed
        Bar {}
    }

    Variants {
        model: root.screensUsed
        PopupLayer {}
    }

    function focusedScreen() {
        const name = Hyprland.focusedMonitor?.name ?? "";
        return root.screensUsed.find(s => s.name === name) ?? root.screensUsed[0];
    }

    // Controle por linha de comando:
    //   qs -c capshell ipc call capshell toggle network
    //   qs -c capshell ipc call capshell dashboard media
    IpcHandler {
        target: "capshell"
        function toggle(name: string): void {
            Popups.toggleOn(root.focusedScreen(), name, name === "messages" ? "discord" : "");
        }
        function dashboard(tab: string): void {
            Popups.toggleOn(root.focusedScreen(), "dashboard", tab || "overview");
        }
        function messages(app: string): void {
            Popups.toggleOn(root.focusedScreen(), "messages", app || "discord");
        }
        function close(): void {
            Popups.close();
        }
        function reloadColors(): void {
            Quickshell.reload(false);
        }
    }
}
