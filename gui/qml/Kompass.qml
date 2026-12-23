pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

// Der Kompass und daneben die Raumsonde; wird es eng, steht sie darunter.
Flickable {
    id: page

    required property Ui.Theme theme
    required property var viewModel
    property Item backdrop: null
    // Platz für die Kopfzeile.
    property real topInset: 54

    readonly property bool wide: width >= 760
    readonly property real column: wide ? (width - 48) / 2 : width - 32
    readonly property real dial: Math.max(200, Math.min(420, column - 40, height - topInset - 130))

    contentWidth: width
    contentHeight: grid.y + grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    GridLayout {
        id: grid
        x: 16
        y: page.topInset + 10
        width: page.width - 32
        columns: page.wide ? 2 : 1
        columnSpacing: 16
        rowSpacing: 16

        Ui.UiPanel {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            theme: page.theme
            backdropSource: page.backdrop
            title: qsTr("Wahrer-Norden-Kompass")

            ColumnLayout {
                width: parent.width
                spacing: 10

                Ui.UiCompass {
                    objectName: "compass"
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: page.dial
                    Layout.preferredHeight: page.dial
                    theme: page.theme
                    heading: page.viewModel.readings.heading * 360
                    windNames: [qsTr("N"), qsTr("NO"), qsTr("O"), qsTr("SO"), qsTr("S"), qsTr("SW"), qsTr("W"), qsTr("NW")]
                    Accessible.name: qsTr("Kompass, wahrer Norden")
                }
                Text {
                    objectName: "compassLabel"
                    Layout.alignment: Qt.AlignHCenter
                    text: "▲ " + qsTr("Wahrer Norden")
                    color: page.theme.readoutText
                    font.family: page.theme.displayFontFamily
                    font.pixelSize: page.theme.fontSize
                    Accessible.ignored: true // der Kompass nennt sich selbst so
                }
            }
        }

        Raumsonde {
            objectName: "probe"
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            theme: page.theme
            backdropSource: page.backdrop
            viewModel: page.viewModel
        }
    }
}
