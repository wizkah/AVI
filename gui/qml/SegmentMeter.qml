pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

// Segmentierter Pegel wie im SpectraLab: eckige Segmente, der Warnbereich ist heller und
// umrandet statt andersfarbig. Nur Anzeige.
Item {
    id: meter

    required property Ui.Theme theme
    property real value: 0 // 0..1
    property int segments: 20
    property real warnAt: 0.85
    readonly property real gap: 2

    implicitWidth: 200
    implicitHeight: 12
    Accessible.role: Accessible.ProgressBar
    Accessible.name: qsTr("Pegel %1 %").arg(Math.round(value * 100))

    Row {
        anchors.fill: parent
        spacing: meter.gap

        Repeater {
            model: meter.segments

            Rectangle {
                required property int index
                readonly property real threshold: (index + 1) / meter.segments
                readonly property bool lit: meter.value >= threshold - 0.5 / meter.segments
                readonly property bool warn: threshold > meter.warnAt

                width: (meter.width - meter.gap * (meter.segments - 1)) / meter.segments
                height: meter.height
                color: !lit ? meter.theme.fieldSurface : warn ? meter.theme.text : meter.theme.accent
                border.width: warn ? 1 : 0
                border.color: meter.theme.text
                opacity: lit ? 1 : 0.7
            }
        }
    }
}
