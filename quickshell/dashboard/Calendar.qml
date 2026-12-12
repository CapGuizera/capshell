import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Calendario do mes com navegacao.
ColumnLayout {
    id: root
    property date today: new Date()
    property int month: today.getMonth()
    property int year: today.getFullYear()
    readonly property int firstDow: Lang.code === "pt" ? 0 : 0   // domingo primeiro, como no mockup
    spacing: 6

    function cells() {
        const first = new Date(year, month, 1);
        const start = new Date(year, month, 1 - ((first.getDay() - firstDow + 7) % 7));
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
            out.push({ d: d.getDate(), inMonth: d.getMonth() === month, today: d.toDateString() === today.toDateString() });
        }
        return out;
    }

    RowLayout {
        Layout.fillWidth: true
        PillButton {
            icon: "chevron-left"
            iconSize: 14
            iconColor: Theme.textDim
            implicitWidth: 24
            implicitHeight: 22
            onClicked: {
                if (root.month === 0) {
                    root.month = 11;
                    root.year--;
                } else
                    root.month--;
            }
        }
        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: {
                const s = Lang.locale.standaloneMonthName(root.month, Locale.LongFormat);
                return s.charAt(0).toUpperCase() + s.slice(1) + " " + root.year;
            }
            font.weight: Font.DemiBold
            color: Theme.accent
        }
        PillButton {
            icon: "chevron-right"
            iconSize: 14
            iconColor: Theme.textDim
            implicitWidth: 24
            implicitHeight: 22
            onClicked: {
                if (root.month === 11) {
                    root.month = 0;
                    root.year++;
                } else
                    root.month++;
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 7
        rowSpacing: 2
        columnSpacing: 0
        Repeater {
            model: 7
            delegate: Txt {
                required property int index
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                horizontalAlignment: Text.AlignHCenter
                text: {
                    const n = Lang.locale.dayName((index + root.firstDow) % 7, Locale.ShortFormat).replace(".", "");
                    return n.charAt(0).toUpperCase() + n.slice(1, 3);
                }
                font.pixelSize: 10
                color: Theme.textDim
            }
        }
        Repeater {
            model: root.cells()
            delegate: Item {
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 24
                Rectangle {
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    radius: 12
                    color: modelData.today ? Theme.accent : "transparent"
                }
                Txt {
                    anchors.centerIn: parent
                    text: modelData.d
                    font.pixelSize: 11
                    font.weight: modelData.today ? Font.Bold : Font.Normal
                    color: modelData.today ? Theme.onAccent : modelData.inMonth ? Theme.text : Theme.textFaint
                }
            }
        }
    }
}
