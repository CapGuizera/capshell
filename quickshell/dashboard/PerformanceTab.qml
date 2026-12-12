import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

ColumnLayout {
    spacing: 12

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 14
        Layout.bottomMargin: 8
        spacing: 0
        Item {
            Layout.fillWidth: true
        }
        Gauge {
            implicitWidth: 150
            implicitHeight: 150
            Layout.alignment: Qt.AlignVCenter
            value: (Stats.gpuTemp ?? 0) / 100
            text: Stats.gpuTemp !== null ? Stats.gpuTemp + "°C" : "–"
            label: Lang.tr("GPU temp")
            cornerValue: Stats.gpuUtil !== null ? Stats.gpuUtil + "%" : ""
            cornerLabel: Lang.tr("Usage")
        }
        Item {
            Layout.fillWidth: true
        }
        Gauge {
            implicitWidth: 196
            implicitHeight: 196
            thickness: 11
            textSize: 36
            value: (Stats.cpuTemp ?? 0) / 100
            text: Stats.cpuTemp !== null ? Stats.cpuTemp + "°C" : "–"
            label: Lang.tr("CPU temp")
            cornerValue: Math.round(Stats.cpu) + "%"
            cornerLabel: Lang.tr("Usage")
        }
        Item {
            Layout.fillWidth: true
        }
        Gauge {
            implicitWidth: 150
            implicitHeight: 150
            Layout.alignment: Qt.AlignVCenter
            value: Stats.memUsed / Stats.memTotal
            text: Stats.gib(Stats.memUsed).replace(" ", "")
            textSize: 24
            label: Lang.tr("Memory")
            cornerValue: Math.round(Stats.memTotal / 1073741824) + " GiB"
            cornerLabel: Lang.tr("Total")
        }
        Item {
            Layout.fillWidth: true
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10
        Card {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            implicitHeight: 46
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10
                Icon {
                    name: "network"
                    size: 16
                    color: Theme.accent
                }
                Txt {
                    text: Lang.tr("Network")
                    Layout.fillWidth: true
                }
                Txt {
                    text: "↓ " + Stats.rate(Stats.netRx) + "   ↑ " + Stats.rate(Stats.netTx)
                    mono: true
                    font.pixelSize: 11
                    color: Theme.textDim
                }
            }
        }
        Card {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            implicitHeight: 46
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10
                Icon {
                    name: "hard-drive"
                    size: 16
                    color: Theme.accent
                }
                Txt {
                    text: Lang.tr("Storage")
                }
                ProgressLine {
                    Layout.fillWidth: true
                    Layout.leftMargin: 6
                    Layout.rightMargin: 6
                    implicitHeight: 5
                    value: Stats.diskUsed / Stats.diskTotal
                }
                Txt {
                    text: Stats.gb(Stats.diskUsed) + " / " + Stats.gb(Stats.diskTotal) + " GB"
                    mono: true
                    font.pixelSize: 11
                    color: Theme.textDim
                }
            }
        }
    }
}
