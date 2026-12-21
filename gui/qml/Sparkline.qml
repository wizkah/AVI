pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import krelantis.ui 1.0 as Ui

// Verlauf der Werte 0..100, neueste rechts.
Item {
    id: line

    required property Ui.Theme theme
    required property var values
    required property int capacity

    Accessible.role: Accessible.Graphic
    Accessible.name: qsTr("Verlauf der Vril-Resonanz")

    readonly property real plotLeft: 28

    // Achsenraster wie im SpectraLab-Liniendiagramm.
    Repeater {
        model: 5
        Item {
            required property int index
            Rectangle {
                x: line.plotLeft
                y: (line.height - 1) * index / 4
                width: line.width - line.plotLeft
                height: 1
                color: line.theme.panelBorder
                opacity: index === 4 ? 0.9 : 0.45
            }
            Text {
                x: 0
                y: (line.height - 1) * index / 4 - height / 2
                width: line.plotLeft - 6
                horizontalAlignment: Text.AlignRight
                text: String(100 - index * 25)
                color: line.theme.textSecondary
                font.family: line.theme.monoFontFamily
                font.pixelSize: 9
            }
        }
    }

    Shape {
        x: line.plotLeft
        width: line.width - line.plotLeft
        height: line.height
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: line.theme.accent
            strokeWidth: 2
            fillColor: "transparent"
            PathPolyline {
                path: line.values.map((v, i) => Qt.point(
                    (line.width - line.plotLeft) * (i + line.capacity - line.values.length) / (line.capacity - 1),
                    line.height * (1 - Math.max(0, Math.min(v, 100)) / 100)))
            }
        }
    }
}
