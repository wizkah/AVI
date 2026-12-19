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

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: line.theme.accent
            strokeWidth: 2
            fillColor: "transparent"
            PathPolyline {
                path: line.values.map((v, i) => Qt.point(
                    line.width * (i + line.capacity - line.values.length) / (line.capacity - 1),
                    line.height * (1 - Math.max(0, Math.min(v, 100)) / 100)))
            }
        }
    }
}
