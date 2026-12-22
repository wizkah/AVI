import QtQuick
import krelantis.ui 1.0 as Ui

// Begrüßung: der Stern des Icons dreht sich um seinen Mittelpunkt und gibt dann die Bühne frei.
Rectangle {
    id: splash

    required property Ui.Theme theme
    // So lange bleibt der Stern stehen; ein Klick kürzt ab.
    property int duration: 2200

    color: "#0d0817" // wie Icon und Ladeseite
    opacity: 1
    visible: opacity > 0

    function dismiss(): void {
        fade.start()
    }

    // Liegt über allem und schluckt Klicks, bis er ausgeblendet ist.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: splash.dismiss()
    }

    Column {
        anchors.centerIn: parent
        spacing: 24

        Image {
            objectName: "splashStar"
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(splash.width, splash.height) * 0.4
            height: width
            source: "qrc:/avi/star.png"
            smooth: true
            mipmap: true

            RotationAnimation on rotation {
                from: 0
                to: 360
                duration: 4000
                loops: Animation.Infinite
                running: splash.visible
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Acroamatic Vril Impostator"
            color: splash.theme.accent
            font.family: splash.theme.displayFontFamily
            font.pixelSize: splash.theme.fontSize + 6
        }
    }

    Timer {
        interval: splash.duration
        running: true
        onTriggered: splash.dismiss()
    }

    NumberAnimation {
        id: fade
        target: splash
        property: "opacity"
        to: 0
        duration: 400
    }
}
