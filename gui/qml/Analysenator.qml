pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

// Messwerte der gewählten Bauweise. Alles wird abgelesen, nichts eingestellt.
Flickable {
    id: page

    required property Ui.Theme theme
    required property var viewModel
    signal menuRequested(point position)

    readonly property var readings: viewModel.readings
    readonly property var design: viewModel.design
    readonly property bool wide: width >= 760

    function percent(value: real): string {
        return value.toFixed(0) + " %"
    }

    function moonName(phase: real): string {
        const names = [qsTr("Neumond"), qsTr("Sichel"), qsTr("Halbmond"), qsTr("Dreiviertel"), qsTr("Vollmond")]
        return names[Math.round((1 - Math.abs(2 * phase - 1)) * 4)]
    }

    function number(value: real, digits: int): string {
        return value.toLocaleString(Qt.locale("de_DE"), "f", digits)
    }

    contentWidth: width
    contentHeight: grid.implicitHeight + 32
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    TapHandler {
        onTapped: point => page.menuRequested(page.mapFromItem(page.contentItem, point.position))
    }

    GridLayout {
        id: grid
        x: 16
        y: 16
        width: page.width - 32
        columns: page.wide ? 2 : 1
        columnSpacing: 16
        rowSpacing: 16

        Ui.UiPanel {
            Layout.fillWidth: true
            Layout.columnSpan: grid.columns
            theme: page.theme
            title: page.design.name
            subtitle: page.design.tagline
            glyph: "◉"

            ColumnLayout {
                width: parent.width
                spacing: 12

                Text {
                    Layout.fillWidth: true
                    text: page.design.lore
                    wrapMode: Text.Wrap
                    color: page.theme.textSecondary
                    font.family: page.theme.fontFamily
                    font.pixelSize: page.theme.fontSize
                }

                LayerStack {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 150
                    theme: page.theme
                    layers: page.design.layers
                }
            }
        }

        Ui.UiPanel {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            theme: page.theme
            title: qsTr("Vril-Analysenator")

            ColumnLayout {
                width: parent.width
                spacing: 10

                Reading {
                    theme: page.theme
                    label: qsTr("Orgon-Fluss")
                    value: page.percent(page.readings.orgonFlux)
                    level: page.readings.orgonFlux / 100
                }
                Reading {
                    theme: page.theme
                    label: qsTr("Vril-Resonanz")
                    value: page.percent(page.readings.vrilResonance)
                    level: page.readings.vrilResonance / 100
                }
                Reading {
                    theme: page.theme
                    label: qsTr("Schwurbel-Index")
                    value: page.percent(page.readings.schwurbelIndex)
                    level: page.readings.schwurbelIndex / 100
                }
                Sparkline {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    theme: page.theme
                    values: page.viewModel.history
                    capacity: 120
                }
                Text {
                    Layout.fillWidth: true
                    Layout.minimumHeight: 2.6 * page.theme.fontSize
                    text: page.readings.verdict
                    wrapMode: Text.Wrap
                    color: page.theme.text
                    font.family: page.theme.displayFontFamily
                    font.pixelSize: page.theme.fontSize + 2
                }
            }
        }

        Ui.UiPanel {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            theme: page.theme
            title: qsTr("Raumsonde")
            subtitle: qsTr("laufend gemessen")

            ColumnLayout {
                width: parent.width
                spacing: 10

                Reading {
                    theme: page.theme
                    label: qsTr("Mondphase")
                    value: page.moonName(page.readings.moonPhase) + " · " + page.number(page.readings.moonPhase, 3)
                    level: page.readings.moonPhase
                }
                Reading {
                    theme: page.theme
                    label: qsTr("Intention")
                    value: page.number(page.readings.intention * 1000, 0) + " mOm"
                    level: page.readings.intention
                }
                Reading {
                    theme: page.theme
                    label: qsTr("Skeptiker im Raum")
                    value: page.number(page.readings.skeptic * 12, 1) + " Stirnrunzeln/min"
                    level: page.readings.skeptic
                }
                Reading {
                    theme: page.theme
                    label: qsTr("WLAN-Smog")
                    value: page.number(page.readings.wifi * 5, 2) + " Balken/m³"
                    level: page.readings.wifi
                }
            }
        }
    }
}
