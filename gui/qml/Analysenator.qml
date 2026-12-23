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
    // Platz für die Kopfzeile.
    property real topInset: 54

    readonly property var readings: viewModel.readings
    readonly property string verdict: readings.verdict
    // Allein würde das Panel auf breiten Fenstern zerfließen.
    readonly property real column: Math.min(640, width - 32)

    onVerdictChanged: vrilPanel.triggerSignalEffect()

    function number(value: real, digits: int): string {
        return value.toLocaleString(Qt.locale("de_DE"), "f", digits)
    }

    contentWidth: width
    contentHeight: grid.y + grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    ColumnLayout {
        id: grid
        x: (page.width - width) / 2
        y: page.topInset + 10
        width: page.column

        Ui.UiPanel {
            id: vrilPanel
            Layout.fillWidth: true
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
    }
}
