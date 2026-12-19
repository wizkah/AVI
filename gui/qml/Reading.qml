pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

// Ein Messwert: Zahl mit Fantasie-Einheit und Pegel. Nur Anzeige.
ColumnLayout {
    id: reading

    required property Ui.Theme theme
    required property string label
    required property string value
    required property real level

    Layout.fillWidth: true
    spacing: 2

    Ui.UiKeyValue {
        Layout.fillWidth: true
        theme: reading.theme
        label: reading.label
        value: reading.value
        arrangement: Ui.UiKeyValue.Inline
    }

    Ui.UiProgressBar {
        Layout.fillWidth: true
        theme: reading.theme
        value: reading.level
        Accessible.name: reading.label
    }
}
