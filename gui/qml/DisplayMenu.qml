pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

Ui.UiMenu {
    id: menu

    required property var viewModel
    property bool faqShown: false
    signal faqRequested
    signal displayChosen
    title: qsTr("Darstellung")
    // Die Vorgabe der Bibliothek liest Window.height am Popup, was Qt mit einer Warnung quittiert.
    implicitHeight: entriesHeight + topPadding + bottomPadding

    Instantiator {
        model: menu.viewModel.displays
        delegate: Ui.UiMenuItem {
            required property var modelData
            theme: menu.theme
            text: modelData.label
            checkable: true
            checked: !menu.faqShown && menu.viewModel.display === modelData.id
            onTriggered: {
                checked = Qt.binding(() => !menu.faqShown && menu.viewModel.display === modelData.id)
                menu.displayChosen()
                menu.viewModel.selectDisplay(modelData.id)
            }
        }
        onObjectAdded: (index, object) => menu.insertItem(index, object)
        onObjectRemoved: (index, object) => menu.removeItem(object)
    }

    Ui.UiMenuSeparator { theme: menu.theme }

    Ui.UiMenuItem {
        theme: menu.theme
        text: qsTr("Klare Sicht (K)")
        enabled: menu.viewModel.figure && !menu.faqShown
        checkable: true
        checked: menu.viewModel.clearView
        onTriggered: {
            menu.viewModel.clearView = checked
            checked = Qt.binding(() => menu.viewModel.clearView)
        }
    }

    Ui.UiMenuSeparator { theme: menu.theme }

    Ui.UiMenuItem {
        theme: menu.theme
        text: qsTr("FAQ")
        checkable: true
        checked: menu.faqShown
        onTriggered: {
            checked = Qt.binding(() => menu.faqShown)
            menu.faqRequested()
        }
    }
}
