pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui
import "FaqEntries.js" as Data

// Häufig gestellte Fragen, die SIE lieber nicht beantwortet sähen.
Flickable {
    id: page

    required property Ui.Theme theme
    // Hintergrund für das Glas der Panels; liegt hinter ihnen im selben Fenster.
    property Item backdrop: null
    property var entries: Data.entries

    contentWidth: width
    contentHeight: list.y + list.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    ColumnLayout {
        id: list
        x: Math.max(16, (page.width - width) / 2)
        y: 64 // Platz für den Menü-Button
        width: Math.min(page.width - 32, 760)
        spacing: 16

        Repeater {
            model: page.entries

            Ui.UiPanel {
                id: entry
                required property var modelData

                Layout.fillWidth: true
                theme: page.theme
                backdropSource: page.backdrop
                Accessible.name: modelData.q

                ColumnLayout {
                    width: parent.width
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        text: entry.modelData.q
                        wrapMode: Text.Wrap
                        color: page.theme.accent
                        font.family: page.theme.displayFontFamily
                        font.pixelSize: page.theme.fontSize + 3
                    }
                    Text {
                        Layout.fillWidth: true
                        text: entry.modelData.a
                        wrapMode: Text.Wrap
                        color: page.theme.text
                        font.family: page.theme.fontFamily
                        font.pixelSize: page.theme.fontSize
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: (entry.modelData.links ?? []).map(l => `<a href="${l.url}">${l.text}</a>`).join(" · ")
                        textFormat: Text.StyledText
                        wrapMode: Text.Wrap
                        color: page.theme.text
                        linkColor: page.theme.accent
                        font.family: page.theme.fontFamily
                        font.pixelSize: page.theme.fontSize
                        onLinkActivated: link => Qt.openUrlExternally(link)
                    }
                }
            }
        }
    }
}
