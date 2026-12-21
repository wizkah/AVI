pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

// Zeigerinstrument im Stil eines VU-Meters (0..100). Nur Anzeige; der Zeiger schwingt mit Trägheit nach.
Item {
    id: meter

    required property Ui.Theme theme
    required property string label
    required property string valueText
    required property real level // 0..1

    readonly property real sweep: 100 // Grad von Anschlag zu Anschlag
    readonly property real redFrom: 0.8
    readonly property real pivotX: width / 2
    readonly property real pivotY: height - 14
    readonly property real radius: Math.max(20, Math.min(pivotY - 22, (width / 2 - 14) / Math.sin(sweep / 2 * Math.PI / 180)))

    implicitHeight: 150
    Accessible.role: Accessible.Indicator
    Accessible.name: label
    Accessible.description: valueText

    function angleOf(fraction: real): real {
        return (fraction - 0.5) * sweep * Math.PI / 180
    }

    onWidthChanged: face.requestPaint()
    onHeightChanged: face.requestPaint()
    Connections {
        target: meter.theme
        function onTextChanged() { face.requestPaint() }
        function onAccentChanged() { face.requestPaint() }
        function onTextSecondaryChanged() { face.requestPaint() }
    }

    Canvas {
        id: face
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const r = meter.radius
            const x = fraction => meter.pivotX + Math.sin(meter.angleOf(fraction)) * r
            const y = fraction => meter.pivotY - Math.cos(meter.angleOf(fraction)) * r
            const arc = (from, to, radius, color, width) => {
                ctx.beginPath()
                ctx.strokeStyle = color
                ctx.lineWidth = width
                ctx.arc(meter.pivotX, meter.pivotY, radius, meter.angleOf(from) - Math.PI / 2,
                        meter.angleOf(to) - Math.PI / 2)
                ctx.stroke()
            }
            arc(0, meter.redFrom, r, meter.theme.accent, 3)
            arc(meter.redFrom, 1, r, meter.theme.text, 5)
            ctx.font = "10px " + meter.theme.monoFontFamily
            ctx.textAlign = "center"
            for (let i = 0; i <= 20; ++i) {
                const f = i / 20
                const major = i % 4 === 0
                const inner = r - (major ? 12 : 6)
                const a = meter.angleOf(f)
                ctx.beginPath()
                ctx.strokeStyle = f > meter.redFrom ? meter.theme.text : meter.theme.textSecondary
                ctx.lineWidth = major ? 2 : 1
                ctx.moveTo(meter.pivotX + Math.sin(a) * inner, meter.pivotY - Math.cos(a) * inner)
                ctx.lineTo(x(f), y(f))
                ctx.stroke()
                if (major) {
                    ctx.fillStyle = meter.theme.textSecondary
                    ctx.fillText(String(i * 5), meter.pivotX + Math.sin(a) * (r - 24),
                                 meter.pivotY - Math.cos(a) * (r - 24) + 4)
                }
            }
        }
    }

    Rectangle {
        id: needle
        width: 2
        height: meter.radius - 4
        x: meter.pivotX - width / 2
        y: meter.pivotY - height
        radius: 0
        color: meter.theme.accent
        antialiasing: true
        transformOrigin: Item.Bottom
        rotation: (Math.max(0, Math.min(meter.level, 1)) - 0.5) * meter.sweep

        // Trägheit wie beim echten VU-Meter: leichtes Überschwingen, dann Ruhe.
        Behavior on rotation {
            SpringAnimation { spring: 4; damping: 0.28; epsilon: 0.05 }
        }
    }

    Rectangle {
        x: meter.pivotX - width / 2
        y: meter.pivotY - height / 2
        width: 12
        height: 12
        radius: 0
        rotation: 45
        color: meter.theme.panelSurface
        border.color: meter.theme.accent
        border.width: 2
    }

    Text {
        x: 4
        y: 2
        text: meter.label
        color: meter.theme.textSecondary
        font.family: meter.theme.fontFamily
        font.pixelSize: meter.theme.fontSize
        font.letterSpacing: 1.2
        font.capitalization: Font.AllUppercase
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 4
        y: 2
        text: meter.valueText
        color: meter.theme.readoutText
        font.family: meter.theme.monoFontFamily
        font.pixelSize: meter.theme.fontSize + 2
    }
}
