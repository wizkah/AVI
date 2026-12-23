pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

// Auswahl unter wenigen Einträgen mit `id` und `label`; meldet nur, was der Nutzer wählt.
Ui.UiTabBar {
    id: selector

    required property var entries
    required property string selected
    signal chosen(string id)

    // Breite als Zeile, auch während die Einträge untereinander stehen.
    readonly property real rowWidth: {
        let sum = 0
        for (let i = 0; i < count; ++i)
            sum += itemAt(i).implicitWidth
        return sum
    }
    property bool ready: false

    model: entries
    onCurrentIndexChanged: {
        if (ready && entries[currentIndex] && entries[currentIndex].id !== selected)
            chosen(entries[currentIndex].id)
    }
    // Erst jetzt binden: beim Aufbau setzt die Leiste von sich aus den ersten Eintrag.
    Component.onCompleted: {
        currentIndex = Qt.binding(() => entries.findIndex(entry => entry.id === selected))
        ready = true
    }
}
