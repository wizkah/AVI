pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

// Kopfzeile: Menü links, in der Mitte die Auswahl der Boards oder Analysenatoren, rechts "Klare Sicht".
// Wird es eng, rückt die Auswahl in eine zweite Zeile und stapelt sich zur Not.
Item {
    id: bar

    required property Ui.Theme theme
    required property var viewModel
    // Falsch auf den Textseiten: dort bleibt nur der Menü-Button.
    property bool choosing: true
    property bool shown: true
    readonly property alias menuButton: menuButton
    signal menuRequested

    readonly property bool figure: viewModel.figure
    readonly property Selector selector: figure ? boards : analysers
    readonly property real side: 12 + Math.max(menuButton.width, figure ? clearButton.width : 0) + 12
    readonly property bool oneRow: selector.rowWidth <= width - 2 * side
    readonly property bool stacked: selector.rowWidth > width - 24

    height: !choosing || oneRow ? 54 : selector.y + selector.height + 10

    component Choice: Selector {
        x: (bar.width - width) / 2
        y: bar.oneRow ? 12 : 50
        width: bar.stacked ? Math.min(260, bar.width - 24) : rowWidth
        orientation: bar.stacked ? Qt.Vertical : Qt.Horizontal
        theme: bar.theme
    }

    Ui.UiButton {
        id: menuButton
        objectName: "menuButton"
        x: 12
        y: 12
        theme: bar.theme
        text: qsTr("Menü")
        visible: bar.shown
        onClicked: bar.menuRequested()
        Accessible.name: qsTr("Darstellung wählen")
    }

    Choice {
        id: boards
        objectName: "boards"
        entries: bar.viewModel.boards
        selected: bar.viewModel.board
        visible: bar.shown && bar.choosing && bar.figure
        onChosen: id => bar.viewModel.selectDisplay(id)
        Accessible.name: qsTr("Board")
    }

    Choice {
        id: analysers
        objectName: "analysers"
        entries: bar.viewModel.analysers
        selected: bar.viewModel.analyser
        visible: bar.shown && bar.choosing && !bar.figure
        onChosen: id => bar.viewModel.selectDisplay(id)
        Accessible.name: qsTr("Analysenator")
    }

    Ui.UiToggleButton {
        id: clearButton
        objectName: "clearButton"
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 12
        theme: bar.theme
        text: qsTr("Klare Sicht")
        checked: bar.viewModel.clearView
        visible: bar.shown && bar.choosing && bar.figure
        onToggled: bar.viewModel.clearView = checked
    }
}
