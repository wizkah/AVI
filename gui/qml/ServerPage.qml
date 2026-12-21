pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

// Der Server, der die Web-App ins lokale Netz strahlt: erst das Zertifikat scannen, dann die Anwendung.
Flickable {
    id: page

    required property Ui.Theme theme
    required property var server
    // Hintergrund für das Glas der Panels; liegt hinter ihnen im selben Fenster.
    property Item backdrop: null

    contentWidth: width
    contentHeight: list.y + list.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    component Note: Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: page.theme.text
        font.family: page.theme.fontFamily
        font.pixelSize: page.theme.fontSize
    }

    component Step: Ui.UiPanel {
        id: step
        property alias matrix: qr.matrix
        property string url
        property string hint

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1 // beide gleich breit, unabhängig von der Textlänge
        theme: page.theme
        backdropSource: page.backdrop

        ColumnLayout {
            width: parent.width
            spacing: 8

            QrCode {
                id: qr
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Math.min(240, step.availableWidth)
                Layout.preferredHeight: Layout.preferredWidth
            }
            Note {
                text: step.url
                horizontalAlignment: Text.AlignHCenter
                color: page.theme.accent
                wrapMode: Text.WrapAnywhere
            }
            Note { text: step.hint }
        }
    }

    ColumnLayout {
        id: list
        x: Math.max(16, (page.width - width) / 2)
        y: 64 // Platz für den Menü-Button
        width: Math.min(page.width - 32, 760)
        spacing: 16

        Ui.UiSwitch {
            objectName: "serverSwitch"
            theme: page.theme
            text: qsTr("Server")
            checked: page.server.running
            onToggled: {
                page.server.running = checked
                checked = Qt.binding(() => page.server.running) // scheitert der Start, springt er zurück
            }
        }

        Note {
            objectName: "serverError"
            visible: text !== ""
            text: page.server.error
        }

        Note {
            visible: !page.server.running
            text: qsTr("Eingeschaltet liefert diese App die Web-Version an Geräte im selben Netz. "
                       + "Fragt die Firewall, braucht sie Zugriff auf private Netzwerke.")
        }

        GridLayout {
            objectName: "serverCodes"
            Layout.fillWidth: true
            visible: page.server.running
            columns: list.width >= 600 ? 2 : 1
            columnSpacing: 16
            rowSpacing: 16

            Step {
                title: qsTr("1 · Zertifikat")
                matrix: page.server.certificateQr
                url: page.server.certificateUrl
                hint: qsTr("Einmal je Gerät. iPhone: in Safari laden, in den Einstellungen das Profil installieren, "
                           + "dann unter Allgemein → Info → Zertifikatsvertrauenseinstellungen einschalten.\n"
                           + "Android: laden, dann in den Einstellungen als CA-Zertifikat installieren.")
            }
            Step {
                title: qsTr("2 · Anwendung")
                matrix: page.server.appQr
                url: page.server.appUrl
                hint: qsTr("Öffnen und „Zum Home-Bildschirm“ bzw. „App installieren“ wählen.")
            }
        }

        Note {
            visible: page.server.running
            font.pixelSize: page.theme.fontSize - 2
            text: qsTr("SHA-256 des Zertifikats: %1").arg(page.server.fingerprint)
        }
    }
}
