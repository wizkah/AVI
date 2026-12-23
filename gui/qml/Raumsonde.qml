pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

// Die laufend gemessene Umgebung.
Ui.UiPanel {
    id: probe

    required property var viewModel
    readonly property var readings: viewModel.readings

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

    function number(value: real, digits: int): string {
        return value.toLocaleString(Qt.locale("de_DE"), "f", digits)
    }

    title: qsTr("Raumsonde")
    subtitle: qsTr("laufend gemessen")

    ColumnLayout {
        width: parent.width
        spacing: 10

        Ui.UiReadout {
            Layout.fillWidth: true
            theme: probe.theme
            label: qsTr("Mondphase") + " · " + probe.moonName(probe.readings.moonPhase)
            value: probe.number(probe.readings.moonPhase, 3)
            level: probe.illumination(probe.readings.moonPhase) / 100
        }
        Ui.UiReadout {
            Layout.fillWidth: true
            theme: probe.theme
            warnAt: 0.85
            label: qsTr("Intention")
            value: probe.number(probe.readings.intention * 1000, 0)
            unit: "mOm"
            level: probe.readings.intention
        }
        Ui.UiReadout {
            Layout.fillWidth: true
            theme: probe.theme
            warnAt: 0.85
            label: qsTr("Skeptiker im Raum")
            value: probe.number(probe.readings.skeptic * 12, 1)
            unit: qsTr("Stirnrunzeln/min")
            level: probe.readings.skeptic
        }
        Ui.UiReadout {
            Layout.fillWidth: true
            theme: probe.theme
            warnAt: 0.85
            label: qsTr("WLAN-Smog")
            value: probe.number(probe.readings.wifi * 5, 2)
            unit: qsTr("Balken/m³")
            level: probe.readings.wifi
        }
    }
}
