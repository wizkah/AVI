pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

// Messwerte der gewählten Bauweise. Einstellen lässt sich nur die Frequenz.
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
    component Notch: Ui.UiButton {
        Layout.preferredWidth: 28
        Layout.preferredHeight: 24
        theme: page.theme
        autoRepeat: true
    }

    // Allein würde das Panel auf breiten Fenstern zerfließen.
    readonly property real column: Math.min(860, width - 32)
    // Das Grün leuchtet hier deutlich länger nach als die Grundeinstellung der Bibliothek.
    readonly property real afterglow: 4.5

    onVerdictChanged: vrilPanel.triggerSignalEffect()

    // "Acquire Signal" in unregelmäßigen Abständen: 3 bis 14 Sekunden.
    Timer {
        objectName: "acquire"
        running: page.visible
        repeat: true
        interval: 3000
        onTriggered: {
            vrilPanel.triggerSignalEffect()
            interval = 3000 + Math.random() * 11000
        }
    }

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
                id: instruments
                width: parent.width
                spacing: 10

                readonly property bool sideBySide: width >= 560

                GridLayout {
                    Layout.fillWidth: true
                    columns: instruments.sideBySide ? 2 : 1
                    columnSpacing: 16
                    rowSpacing: 10

                    Ui.UiVuMeter {
                        objectName: "vuMeter"
                        persistenceScale: page.afterglow
                        Layout.fillWidth: true
                        Layout.preferredHeight: 170
                        theme: page.theme
                        label: qsTr("Vril-Resonanz")
                        valueText: page.number(page.readings.vrilResonance, 0) + " %"
                        level: page.readings.vrilResonance / 100
                    }

                    RowLayout {
                        objectName: "tuner"
                        Layout.alignment: Qt.AlignCenter
                        spacing: 10
                        activeFocusOnTab: true
                        Keys.onUpPressed: page.viewModel.tune(1)
                        Keys.onDownPressed: page.viewModel.tune(-1)

                        Ui.UiReadout {
                            Layout.fillWidth: false
                            theme: page.theme
                            size: Ui.UiReadout.Large
                            label: qsTr("Frequenz")
                            value: page.number(page.viewModel.frequency, 2)
                            unit: "Hz"
                        }
                        // Maße der Pfeilknöpfe wie im Spectral UI Laboratory.
                        ColumnLayout {
                            spacing: 4


                            Notch {
                                objectName: "tuneUp"
                                text: "▲"
                                onClicked: page.viewModel.tune(1)
                                Accessible.name: qsTr("Frequenz erhöhen")
                            }
                            Notch {
                                objectName: "tuneDown"
                                text: "▼"
                                onClicked: page.viewModel.tune(-1)
                                Accessible.name: qsTr("Frequenz verringern")
                            }
                        }
                    }
                }

                // Die Balkenanzeigen stehen beisammen.
                GridLayout {
                    Layout.fillWidth: true
                    columns: instruments.sideBySide ? 2 : 1
                    columnSpacing: 16
                    rowSpacing: 10

                    Ui.UiReadout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        theme: page.theme
                        label: qsTr("Orgon-Fluss")
                        value: page.number(page.readings.orgonFlux, 0)
                        unit: "%"
                        level: page.readings.orgonFlux / 100
                    }
                    Ui.UiReadout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        theme: page.theme
                        label: qsTr("Schwurbel-Index")
                        value: page.number(page.readings.schwurbelIndex, 0)
                        unit: "%"
                        level: page.readings.schwurbelIndex / 100
                    }
                }

                Ui.UiWaveform {
                    objectName: "waveform"
                    persistenceScale: page.afterglow
                    Layout.fillWidth: true
                    Layout.preferredHeight: 140
                    theme: page.theme
                    label: qsTr("Vril-Wellenform")
                    samples: page.readings.waveform
                }
                Ui.UiSpectrum {
                    objectName: "spectrum"
                    persistenceScale: page.afterglow
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    theme: page.theme
                    label: qsTr("Orgon-Spektrum")
                    values: page.readings.spectrum
                }
                Text {
                    Layout.fillWidth: true
                    Layout.minimumHeight: 1.4 * page.theme.fontSize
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
