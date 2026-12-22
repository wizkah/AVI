pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

Ui.UiMenu {
    id: menu

    required property var viewModel
    property string page: ""
    property bool serverAvailable: false
    property bool noticeAvailable: false
    signal pageRequested(string page)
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
            checked: menu.page === "" && menu.viewModel.display === modelData.id
            onTriggered: {
                checked = Qt.binding(() => menu.page === "" && menu.viewModel.display === modelData.id)
                menu.displayChosen()
                menu.viewModel.selectDisplay(modelData.id)
            }
        }
        onObjectAdded: (index, object) => menu.insertItem(index, object)
        onObjectRemoved: (index, object) => menu.removeItem(object)
    }

    Ui.UiMenuSeparator { theme: menu.theme }

    Ui.UiMenuItem {
        id: serverEntry
        theme: menu.theme
        text: qsTr("Server")
        checkable: true
        checked: menu.page === "server"
        onTriggered: {
            checked = Qt.binding(() => menu.page === "server")
            menu.pageRequested("server")
        }
    }

    Ui.UiMenuItem {
        id: noticeEntry
        theme: menu.theme
        text: qsTr("Hinweis")
        checkable: true
        checked: menu.page === "notice"
        onTriggered: {
            checked = Qt.binding(() => menu.page === "notice")
            menu.pageRequested("notice")
        }
    }

    Ui.UiMenuItem {
        theme: menu.theme
        text: qsTr("FAQ")
        checkable: true
        checked: menu.page === "faq"
        onTriggered: {
            checked = Qt.binding(() => menu.page === "faq")
            menu.pageRequested("faq")
        }
    }

    // Im Browser gibt es den Eintrag nicht; ein bloß verstecktes Element hielte seinen Platz.
    Component.onCompleted: {
        if (!serverAvailable)
            removeItem(serverEntry)
        if (!noticeAvailable)
            removeItem(noticeEntry)
    }
}
