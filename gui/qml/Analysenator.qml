pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

// Messwerte der gewählten Bauweise. Alles wird abgelesen, nichts eingestellt.
Flickable {
    id: page

    required property Ui.Theme theme
    required property var viewModel
    // Hintergrund für das Glas der Panels; liegt hinter ihnen im selben Fenster.
    property Item backdrop: null

    readonly property var readings: viewModel.readings
    readonly property string verdict: readings.verdict
    readonly property bool wide: width >= 760

    function percent(value: real): string {
        return value.toFixed(0) + " %"
    }

    // Acht Phasen; 0 und 1 sind Neumond, bis 0,5 nimmt der Mond zu.
    function moonName(phase: real): string {
        const names = [qsTr("Neumond"), qsTr("Zunehmende Sichel"), qsTr("Erstes Viertel"), qsTr("Zunehmender Mond"),
                       qsTr("Vollmond"), qsTr("Abnehmender Mond"), qsTr("Letztes Viertel"), qsTr("Abnehmende Sichel")]
        return names[Math.round(phase * 8) % 8]
    }

    // Beleuchteter Anteil der Scheibe in Prozent.
    function illumination(phase: real): real {
        return 50 - 50 * Math.cos(2 * Math.PI * phase)
    }

    onVerdictChanged: vrilPanel.triggerSignalEffect()

    function number(value: real, digits: int): string {
        return value.toLocaleString(Qt.locale("de_DE"), "f", digits)
    }

    contentWidth: width
    contentHeight: grid.y + grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    GridLayout {
        id: grid
        x: 16
        y: 64 // Platz für den Menü-Button
        width: page.width - 32
        columns: page.wide ? 2 : 1
        columnSpacing: 16
        rowSpacing: 16

        Ui.UiPanel {
            id: vrilPanel
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            theme: page.theme
            backdropSource: page.backdrop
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
                VuMeter {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 150
                    theme: page.theme
                    label: qsTr("Vril-Resonanz")
                    valueText: page.percent(page.readings.vrilResonance)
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
            backdropSource: page.backdrop
            title: qsTr("Raumsonde")
            subtitle: qsTr("laufend gemessen")

            ColumnLayout {
                width: parent.width
                spacing: 10

                Compass {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 170
                    Layout.preferredHeight: 192
                    theme: page.theme
                    heading: page.readings.heading
                }
                Reading {
                    theme: page.theme
                    label: qsTr("Mondphase") + " · " + page.moonName(page.readings.moonPhase)
                    value: page.number(page.readings.moonPhase, 3)
                    level: page.illumination(page.readings.moonPhase) / 100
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
