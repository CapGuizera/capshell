//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.services
import qs.bar
import qs.popups

// capshell: bar + panels for Hyprland/HyDE, made with Quickshell.
ShellRoot {
    id: root

    // "excludeScreens" in config.json: outputs that never get a bar (e.g. a headless/streaming output)
    readonly property var screensUsed: Config.onlyScreen ? Quickshell.screens.filter(s => s.name === Config.onlyScreen) : Quickshell.screens.filter(s => (Config.get("excludeScreens") || []).indexOf(s.name) < 0)

    // screenshots only (CAPSHELL_WALL=image): paints a background on the test output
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

    // Command line control:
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
