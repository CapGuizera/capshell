import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

Item {
    implicitHeight: Weather.ok ? row.implicitHeight : 120

    ColumnLayout {
        visible: !Weather.ok
        anchors.centerIn: parent
        spacing: 6
        Icon {
            Layout.alignment: Qt.AlignHCenter
            name: "cloud"
            size: 26
            color: Theme.textFaint
        }
        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: Lang.tr("Weather unavailable")
            color: Theme.textDim
        }
    }

    RowLayout {
        id: row
        visible: Weather.ok
        width: parent.width
        spacing: 10

        // ---- agora
        Card {
            Layout.preferredWidth: 250
            Layout.fillHeight: true
            implicitHeight: nowCol.implicitHeight + 32
            ColumnLayout {
                id: nowCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 18
                RowLayout {
                    spacing: 14
                    Icon {
                        name: Weather.icon(Weather.current.code, Weather.current.is_day)
                        size: 50
                        stroke: 1.6
                        color: Theme.accent
                    }
                    ColumnLayout {
                        spacing: 0
                        Txt {
                            text: (Weather.current.temp ?? "") + "°"
                            font.pixelSize: 40
                            font.weight: Font.Bold
                        }
                        Txt {
                            text: Lang.weatherText(Weather.current.code) + " • H " + Weather.today.max + "° L " + Weather.today.min + "°"
                            font.pixelSize: 11
                            color: Theme.textDim
                        }
                    }
                }
                GridLayout {
                    columns: 2
                    columnSpacing: 18
                    rowSpacing: 12
                    Repeater {
                        model: [
                            ["droplets", "Humidity", (Weather.current.humidity ?? "–") + "%"],
                            ["wind", "Wind", (Weather.current.wind ?? "–") + (Weather.w.units === "imperial" ? " mph" : " km/h")],
                            ["sunset", "Sunset", Weather.today.sunset ?? "–"],
                            ["eye", "Visibility", (Weather.current.visibility ?? "–") + (Weather.w.units === "imperial" ? " mi" : " km")]
                        ]
                        delegate: RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 10
                            Icon {
                                name: modelData[0]
                                size: 15
                                color: Theme.accent
                            }
                            ColumnLayout {
                                spacing: 0
                                Txt {
                                    text: Lang.tr(modelData[1])
                                    font.pixelSize: 10
                                    color: Theme.textDim
                                }
                                Txt {
                                    text: modelData[2]
                                    font.weight: Font.DemiBold
                                }
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            // ---- proximas horas
            Card {
                Layout.fillWidth: true
                implicitHeight: 92
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4
                    Repeater {
                        model: [{ time: Lang.tr("Now"), temp: Weather.current.temp, code: Weather.current.code, is_day: Weather.current.is_day, now: true }].concat(Weather.hourly.slice(0, 5))
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 9
                            color: modelData.now ? Theme.selected : "transparent"
                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 6
                                Txt {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData.time
                                    mono: true
                                    font.pixelSize: 10
                                    color: Theme.textDim
                                }
                                Icon {
                                    Layout.alignment: Qt.AlignHCenter
                                    name: Weather.icon(modelData.code, modelData.is_day)
                                    size: 20
                                    stroke: 1.8
                                    color: Theme.accent
                                }
                                Txt {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modelData.temp + "°"
                                    font.weight: Font.DemiBold
                                }
                            }
                        }
                    }
                }
            }

            // ---- proximos dias
            Card {
                id: daysCard
                Layout.fillWidth: true
                implicitHeight: days.implicitHeight + 20
                readonly property real lo: Math.min.apply(null, Weather.daily.map(d => d.min))
                readonly property real hi: Math.max.apply(null, Weather.daily.map(d => d.max))
                ColumnLayout {
                    id: days
                    anchors.fill: parent
                    anchors.margins: 10
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 4
                    Repeater {
                        model: Weather.daily
                        delegate: RowLayout {
                            id: dayRow
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true
                            implicitHeight: 26
                            spacing: 12
                            Txt {
                                Layout.preferredWidth: 52
                                text: Weather.dayName(dayRow.modelData.date, dayRow.index)
                            }
                            Icon {
                                name: Weather.icon(dayRow.modelData.code, 1)
                                size: 16
                                color: Theme.accent
                            }
                            Txt {
                                Layout.preferredWidth: 30
                                Layout.leftMargin: 14
                                horizontalAlignment: Text.AlignRight
                                text: dayRow.modelData.min + "°"
                                mono: true
                                color: Theme.textDim
                            }
                            Item {
                                Layout.fillWidth: true
                                implicitHeight: 4
                                Rectangle {
                                    anchors.fill: parent
                                    radius: 2
                                    color: Theme.track
                                }
                                Rectangle {
                                    readonly property real span: Math.max(1, daysCard.hi - daysCard.lo)
                                    x: parent.width * (dayRow.modelData.min - daysCard.lo) / span
                                    width: Math.max(6, parent.width * (dayRow.modelData.max - dayRow.modelData.min) / span)
                                    height: 4
                                    radius: 2
                                    color: Theme.accent
                                }
                            }
                            Txt {
                                Layout.preferredWidth: 30
                                text: dayRow.modelData.max + "°"
                                mono: true
                            }
                        }
                    }
                }
            }
        }
    }
}
