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

                Ui.UiReadout {
                    Layout.fillWidth: true
                    theme: page.theme
                    label: qsTr("Orgon-Fluss")
                    value: page.number(page.readings.orgonFlux, 0)
                    unit: "%"
                    level: page.readings.orgonFlux / 100
                }
                Ui.UiVuMeter {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 170
                    theme: page.theme
                    label: qsTr("Vril-Resonanz")
                    valueText: page.number(page.readings.vrilResonance, 0) + " %"
                    level: page.readings.vrilResonance / 100
                }
                Ui.UiReadout {
                    Layout.fillWidth: true
                    theme: page.theme
                    label: qsTr("Schwurbel-Index")
                    value: page.number(page.readings.schwurbelIndex, 0)
                    unit: "%"
                    level: page.readings.schwurbelIndex / 100
                }
                Ui.UiChart {
                    objectName: "history"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 150
                    theme: page.theme
                    title: qsTr("Verlauf der Vril-Resonanz")
                    capacity: 120
                    sampleInterval: 0.1
                    unit: "%"
                    series: [{ name: qsTr("Vril-Resonanz"), values: page.viewModel.history }]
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

                Ui.UiCompass {
                    objectName: "compass"
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 200
                    Layout.preferredHeight: 200
                    theme: page.theme
                    heading: page.readings.heading * 360
                    windNames: [qsTr("N"), qsTr("NO"), qsTr("O"), qsTr("SO"), qsTr("S"), qsTr("SW"), qsTr("W"), qsTr("NW")]
                    Accessible.name: qsTr("Kompass, wahrer Norden")
                }
                Text {
                    objectName: "compassLabel"
                    Layout.alignment: Qt.AlignHCenter
                    text: "▲ " + qsTr("Wahrer Norden")
                    color: page.theme.readoutText
                    font.family: page.theme.displayFontFamily
                    font.pixelSize: page.theme.fontSize
                    Accessible.ignored: true // der Kompass nennt sich selbst so
                }
                Ui.UiReadout {
                    Layout.fillWidth: true
                    theme: page.theme
                    label: qsTr("Mondphase") + " · " + page.moonName(page.readings.moonPhase)
                    value: page.number(page.readings.moonPhase, 3)
                    level: page.illumination(page.readings.moonPhase) / 100
                }
                Ui.UiReadout {
                    Layout.fillWidth: true
                    theme: page.theme
                    warnAt: 0.85
                    label: qsTr("Intention")
                    value: page.number(page.readings.intention * 1000, 0)
                    unit: "mOm"
                    level: page.readings.intention
                }
                Ui.UiReadout {
                    Layout.fillWidth: true
                    theme: page.theme
                    warnAt: 0.85
                    label: qsTr("Skeptiker im Raum")
                    value: page.number(page.readings.skeptic * 12, 1)
                    unit: qsTr("Stirnrunzeln/min")
                    level: page.readings.skeptic
                }
                Ui.UiReadout {
                    Layout.fillWidth: true
                    theme: page.theme
                    warnAt: 0.85
                    label: qsTr("WLAN-Smog")
                    value: page.number(page.readings.wifi * 5, 2)
                    unit: qsTr("Balken/m³")
                    level: page.readings.wifi
                }
            }
        }
    }
}
