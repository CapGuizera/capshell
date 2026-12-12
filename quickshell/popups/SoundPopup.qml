import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

PopupCard {
    id: root
    implicitWidth: 300

    PopupHeader {
        icon: Audio.icon
        title: Lang.tr("Sound")
        checked: !Audio.muted
        onToggled: Audio.toggleMute()
    }
    Card {
        Layout.fillWidth: true
        implicitHeight: sl.implicitHeight + 20
        ColumnLayout {
            id: sl
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8
            Slider {
                Layout.fillWidth: true
                icon: Audio.icon
                value: Audio.volume
                muted: Audio.muted
                onMoved: v => Audio.setVolume(v)
                onIconClicked: Audio.toggleMute()
            }
            Slider {
                Layout.fillWidth: true
                icon: Audio.micMuted ? "mic-off" : "mic"
                value: Audio.micVolume
                muted: Audio.micMuted
                onMoved: v => Audio.setMic(v)
                onIconClicked: Audio.toggleMicMute()
            }
        }
    }
    SectionLabel {
        text: Lang.tr("Output")
        Layout.leftMargin: 4
        Layout.topMargin: 2
    }
    Repeater {
        model: Config.demo ? Audio.demoSinks : Audio.sinks
        delegate: ListRow {
            required property var modelData
            readonly property bool isDefault: Config.demo ? modelData.active : modelData === Audio.sink
            Layout.fillWidth: true
            icon: Config.demo ? modelData.icon : Audio.nodeIcon(modelData)
            text: Config.demo ? modelData.name : Audio.nodeName(modelData)
            selected: isDefault
            trailing: isDefault ? Lang.tr("Active") : ""
            onClicked: if (!Config.demo)
                Audio.setDefault(modelData)
        }
    }
    WideButton {
        Layout.fillWidth: true
        Layout.topMargin: 2
        icon: "settings"
        text: Lang.tr("Sound settings")
        onClicked: {
            Popups.close();
            Config.run(Config.get("commands.soundSettings"));
        }
    }
}
