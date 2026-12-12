import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Central dashboard with tabs.
PopupCard {
    id: root
    implicitWidth: 780
    padding: 10
    spacing: 10

    readonly property var tabs: [
        { id: "overview", icon: "layout-panel-left", label: "Overview" },
        { id: "media", icon: "list-music", label: "Media" },
        { id: "performance", icon: "gauge", label: "Performance" },
        { id: "weather", icon: "cloud-sun", label: "Weather" },
        { id: "settings", icon: "settings", label: "Settings" }
    ]

    // the GPU is only read while the dashboard is open
    Component.onCompleted: Stats.detailUsers++
    Component.onDestruction: Stats.detailUsers--

    // ---- tabs
    Item {
        Layout.fillWidth: true
        implicitHeight: 48
        RowLayout {
            anchors.fill: parent
            spacing: 0
            Repeater {
                model: root.tabs
                delegate: Item {
                    id: tab
                    required property var modelData
                    readonly property bool cur: Popups.tab === modelData.id
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        Icon {
                            Layout.alignment: Qt.AlignHCenter
                            name: tab.modelData.icon
                            size: 16
                            color: tab.cur ? Theme.accent : hov.containsMouse ? Theme.text : Theme.textDim
                        }
                        Txt {
                            Layout.alignment: Qt.AlignHCenter
                            text: Lang.tr(tab.modelData.label)
                            font.weight: Font.DemiBold
                            font.pixelSize: 11
                            color: tab.cur ? Theme.accent : hov.containsMouse ? Theme.text : Theme.textDim
                        }
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        width: tab.cur ? 46 : 0
                        height: 2
                        radius: 1
                        color: Theme.accent
                        Behavior on width {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                    MouseArea {
                        id: hov
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Popups.tab = tab.modelData.id
                    }
                }
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.panelBorder
        }
    }

    // ---- content
    Item {
        Layout.fillWidth: true
        implicitHeight: page.item ? page.item.implicitHeight : 0
        Behavior on implicitHeight {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
        clip: true
        Loader {
            id: page
            width: parent.width
            sourceComponent: {
                switch (Popups.tab) {
                case "media":
                    return media;
                case "performance":
                    return perf;
                case "weather":
                    return weather;
                case "settings":
                    return settings;
                }
                return overview;
            }
        }
    }

    Component {
        id: overview
        OverviewTab {}
    }
    Component {
        id: media
        MediaTab {}
    }
    Component {
        id: perf
        PerformanceTab {}
    }
    Component {
        id: weather
        WeatherTab {}
    }
    Component {
        id: settings
        SettingsTab {}
    }
}
