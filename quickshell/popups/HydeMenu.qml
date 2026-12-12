import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// HyDE menu (same actions as the Waybar button), two columns:
// categories on the left, the category's actions on the right.
PopupCard {
    id: root
    padding: 8
    implicitWidth: left.implicitWidth + (cat !== "" ? right.implicitWidth + 9 : 0) + padding * 2
    Behavior on implicitWidth {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }
    property string cat: Config.demo ? (Quickshell.env("CAPSHELL_HYDECAT") || "colors") : ""

    function run(cmd) {
        Popups.close();
        Config.run(cmd);
    }

    readonly property var cats: [
        { id: "animations", icon: "wand-sparkles", label: "Animations", items: [{ icon: "sparkles", label: "Select animation", cmd: "hyde-shell animations --select" }] },
        { id: "wallpaper", icon: "image", label: "Wallpaper", items: [
                { icon: "layers", label: "Select wallpaper", cmd: "hyde-shell wallpaper --select --global" },
                { icon: "chevron-right", label: "Next wallpaper", cmd: "hyde-shell wallpaper --next --global" },
                { icon: "chevron-left", label: "Previous wallpaper", cmd: "hyde-shell wallpaper --previous --global" },
                { icon: "refresh-cw", label: "Random wallpaper", cmd: "hyde-shell wallpaper --random --global" }] },
        { id: "theme", icon: "palette", label: "Theme", items: [
                { icon: "layers", label: "Select theme", cmd: "hyde-shell themeselect" },
                { icon: "chevron-right", label: "Next theme", cmd: "hyde-shell themeswitch -n" },
                { icon: "chevron-left", label: "Previous theme", cmd: "hyde-shell themeswitch -p" },
                { icon: "external-link", label: "More themes", cmd: "hyde-shell app -T -- hydectl theme import" },
                { icon: "paintbrush", label: "Wallbash mode", cmd: "hyde-shell wallbashtoggle -m" }] },
        { id: "colors", icon: "swatch-book", label: "Bar colors", items: [] },
        { id: "bar", icon: "panel-top", label: "Bar", items: [
                { icon: "rotate-ccw", label: "Reload capshell", cmd: "capshell restart" },
                { icon: "settings", label: "Edit config", cmd: "capshell config" },
                { icon: "log-out", label: "Back to Waybar", cmd: "capshell use-waybar" }] },
        { id: "workflows", icon: "workflow", label: "Workflows", items: [{ icon: "layers", label: "Select workflow", cmd: "hyde-shell workflows --select" }] },
        { id: "lockscreen", icon: "lock", label: "Lockscreen", items: [{ icon: "layers", label: "Select lockscreen", cmd: "hyde-shell lockscreen --select" }] },
        { id: "eyecare", icon: "eye", label: "Eye care", items: [] }
    ]
    readonly property var current: cats.find(c => c.id === cat) ?? null

    RowLayout {
        spacing: 8

        // ---------------- categories
        ColumnLayout {
            id: left
            Layout.alignment: Qt.AlignTop
            spacing: 1
            Repeater {
                model: root.cats
                delegate: ListRow {
                    required property var modelData
                    Layout.preferredWidth: 210
                    implicitHeight: 34
                    icon: modelData.icon
                    text: Lang.tr(modelData.label)
                    selected: root.cat === modelData.id
                    trailingIcon: "chevron-right"
                    onClicked: root.cat = root.cat === modelData.id ? "" : modelData.id
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 4
                Layout.bottomMargin: 4
                implicitHeight: 1
                color: Theme.panelBorder
            }
            ListRow {
                Layout.preferredWidth: 210
                icon: "search"
                text: Lang.tr("App launcher")
                onClicked: root.run(Config.get("commands.launcher"))
            }
            ListRow {
                Layout.preferredWidth: 210
                icon: "keyboard"
                text: Lang.tr("Keybinds")
                onClicked: root.run("hyde-shell keybinds_hint")
            }
            ListRow {
                Layout.preferredWidth: 210
                icon: "info"
                text: Lang.tr("About HyDE")
                onClicked: root.run("xdg-open https://hydeproject.pages.dev")
            }
        }

        Rectangle {
            visible: root.cat !== ""
            Layout.fillHeight: true
            implicitWidth: 1
            color: Theme.panelBorder
        }

        // ---------------- actions
        ColumnLayout {
            id: right
            visible: root.cat !== ""
            Layout.alignment: Qt.AlignTop
            spacing: 1

            SectionLabel {
                text: root.current ? Lang.tr(root.current.label) : ""
                Layout.leftMargin: 10
                Layout.topMargin: 6
                Layout.bottomMargin: 4
            }
            Repeater {
                model: root.current ? root.current.items : []
                delegate: ListRow {
                    required property var modelData
                    Layout.preferredWidth: 250
                    icon: modelData.icon
                    text: Lang.tr(modelData.label)
                    onClicked: root.run(modelData.cmd)
                }
            }

            // Bar colors
            ColorPicker {
                visible: root.cat === "colors"
                Layout.preferredWidth: 250
                Layout.leftMargin: 10
                Layout.rightMargin: 8
                Layout.bottomMargin: 8
                Layout.topMargin: 2
            }

            // Eye care: hyprsunset (temperature and gamma) + shaders
            ColumnLayout {
                visible: root.cat === "eyecare"
                Layout.preferredWidth: 250
                spacing: 6
                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 10
                    Layout.rightMargin: 6
                    Icon {
                        name: "sun-moon"
                        size: 15
                        color: Theme.text
                    }
                    Txt {
                        Layout.fillWidth: true
                        text: Lang.tr("Hyprsunset")
                        Layout.leftMargin: 4
                    }
                    Toggle {
                        checked: Sys.sunEnabled
                        onToggled: Config.run("hyde-shell hyprsunset -t -q")
                    }
                }
                SectionLabel {
                    text: Lang.tr("Temperature")
                    Layout.leftMargin: 10
                    Layout.topMargin: 4
                }
                Flow {
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    Layout.rightMargin: 4
                    spacing: 5
                    Repeater {
                        model: [["identity", Lang.tr("Default")], ["3000", "3000K"], ["4000", "4000K"], ["5000", "5000K"], ["6500", "6500K"], ["7500", "7500K"], ["9000", "9000K"], ["10000", "10000K"]]
                        delegate: Chip {
                            required property var modelData
                            text: modelData[1]
                            selected: modelData[0] === "identity" ? Sys.sunTemp === 6500 : (Sys.sunTemp === parseInt(modelData[0]) && Sys.sunTemp !== 6500)
                            onClicked: Config.run("hyde-shell hyprsunset --cm temp -s " + modelData[0] + " -q")
                        }
                    }
                }
                SectionLabel {
                    text: Lang.tr("Gamma")
                    Layout.leftMargin: 10
                    Layout.topMargin: 4
                }
                Flow {
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    Layout.rightMargin: 4
                    spacing: 5
                    Repeater {
                        model: [100, 90, 80, 70, 60, 50, 40, 30, 20]
                        delegate: Chip {
                            required property int modelData
                            text: modelData
                            selected: Sys.sunGamma === modelData
                            onClicked: Config.run("hyde-shell hyprsunset --cm gamma -s " + modelData + " -q")
                        }
                    }
                }
                ListRow {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    icon: "blend"
                    text: Lang.tr("Shaders")
                    trailingIcon: "chevron-right"
                    onClicked: root.run("hyde-shell shaders --select")
                }
            }
        }
    }

    component Chip: Rectangle {
        id: chip
        property string text
        property bool selected
        signal clicked
        implicitWidth: ct.implicitWidth + 16
        implicitHeight: 24
        radius: 7
        color: selected ? Theme.accent : cm.containsMouse ? Theme.hover : Theme.card
        border.width: 1
        border.color: selected ? Theme.accent : Theme.cardBorder
        Txt {
            id: ct
            anchors.centerIn: parent
            text: chip.text
            mono: true
            font.pixelSize: 11
            color: chip.selected ? Theme.onAccent : Theme.text
        }
        MouseArea {
            id: cm
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.clicked()
        }
    }
}
