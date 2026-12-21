pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

// Kompass auf wahren Norden: Die Rose dreht sich gegen den Kurs des Geräts, die rote Spitze bleibt bei Nord.
Item {
    id: compass

    required property Ui.Theme theme
    required property real heading // Kreisbruchteil: 0 = Nord, 0.25 = Ost

    readonly property real degrees: ((heading * 360) % 360 + 360) % 360
    readonly property var winds: [qsTr("N"), qsTr("NO"), qsTr("O"), qsTr("SO"), qsTr("S"), qsTr("SW"), qsTr("W"), qsTr("NW")]
    readonly property string wind: winds[Math.round(degrees / 45) % 8]
    readonly property real readoutHeight: 22
    readonly property real size: Math.min(width, height - readoutHeight)

    implicitWidth: 170
    implicitHeight: 192
    Accessible.role: Accessible.Indicator
    Accessible.name: qsTr("Kompass, wahrer Norden")
    Accessible.description: degrees.toFixed(0) + "° " + wind

    onSizeChanged: rose.requestPaint()
    Connections {
        target: compass.theme
        function onTextChanged() { rose.requestPaint() }
        function onAccentChanged() { rose.requestPaint() }
    }

    Canvas {
        id: rose
        x: (compass.width - compass.size) / 2
        y: 0
        width: compass.size
        height: compass.size
        antialiasing: true
        smooth: true
        transformOrigin: Item.Center
        rotation: -compass.heading * 360

        // Kürzester Weg über den Nulldurchgang, kein Zurückspulen.
        Behavior on rotation {
            RotationAnimation { direction: RotationAnimation.Shortest; duration: 140 }
        }

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            const c = width / 2
            const r = c - 6
            ctx.beginPath()
            ctx.strokeStyle = compass.theme.accent
            ctx.lineWidth = 2
            ctx.arc(c, c, r, 0, 2 * Math.PI)
            ctx.stroke()
            for (let deg = 0; deg < 360; deg += 10) {
                const a = deg * Math.PI / 180
                const major = deg % 90 === 0
                const len = major ? 14 : deg % 30 === 0 ? 9 : 5
                ctx.beginPath()
                ctx.strokeStyle = compass.theme.text
                ctx.lineWidth = major ? 2 : 1
                ctx.moveTo(c + Math.sin(a) * (r - len), c - Math.cos(a) * (r - len))
                ctx.lineTo(c + Math.sin(a) * r, c - Math.cos(a) * r)
                ctx.stroke()
            }
            ctx.font = "bold 13px " + compass.theme.monoFontFamily
            ctx.textAlign = "center"
            ctx.textBaseline = "middle"
            const letters = [[0, "N"], [90, "O"], [180, "S"], [270, "W"]]
            for (const [deg, letter] of letters) {
                const a = deg * Math.PI / 180
                ctx.save()
                ctx.translate(c + Math.sin(a) * (r - 26), c - Math.cos(a) * (r - 26))
                ctx.rotate(a)
                ctx.fillStyle = deg === 0 ? compass.theme.accent : compass.theme.text
                ctx.fillText(letter, 0, 0)
                ctx.restore()
            }
            // Nordnadel: rot nach Norden, hell nach Süden.
            ctx.beginPath()
            ctx.fillStyle = compass.theme.accent
            ctx.moveTo(c, c - r + 44)
            ctx.lineTo(c - 6, c)
            ctx.lineTo(c + 6, c)
            ctx.closePath()
            ctx.fill()
            ctx.beginPath()
            ctx.fillStyle = compass.theme.textSecondary
            ctx.moveTo(c, c + r - 44)
            ctx.lineTo(c - 6, c)
            ctx.lineTo(c + 6, c)
            ctx.closePath()
            ctx.fill()
        }
    }

    // Steuerstrich: Hier zeigt das Gerät hin.
    Rectangle {
        x: compass.width / 2 - 1
        y: -2
        width: 2
        height: 12
        color: compass.theme.text
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: compass.size + 4
        text: compass.degrees.toFixed(0).padStart(3, "0") + "° " + compass.wind
        color: compass.theme.readoutText
        font.family: compass.theme.monoFontFamily
        font.pixelSize: compass.theme.fontSize
    }
}
