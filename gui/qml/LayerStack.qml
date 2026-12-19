pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

// Querschnitt durch die Schichten eines Bretts.
Column {
    id: stack

    required property Ui.Theme theme
    required property var layers
    readonly property real total: layers.reduce((sum, l) => sum + l.thicknessMm, 0)

    function tone(kind: string, index: int): color {
        const shift = (index % 3) * 0.06
        if (kind === "organic")
            return Qt.hsla((45 + index * 7) / 360, 0.55, 0.65 - shift, 1)
        if (kind === "metallic")
            return Qt.hsla(210 / 360, 0.08, 0.65 - shift, 1)
        return Qt.hsla(185 / 360, 0.7, 0.75 - shift, 1)
    }

    Repeater {
        model: stack.layers

        Item {
            id: slice
            required property var modelData
            required property int index
            width: stack.width
            height: stack.total > 0 ? stack.height * modelData.thicknessMm / stack.total : 0

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: stack.theme.radius
                color: stack.tone(slice.modelData.kind, slice.index)
            }

            Text {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                visible: slice.height >= 14
                text: slice.modelData.material
                color: "#dd000000"
                font.family: stack.theme.fontFamily
                font.pixelSize: 11
            }
        }
    }
}
