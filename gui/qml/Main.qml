pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui

Window {
    id: window

    required property var viewModel
    // Klare Sicht gibt es nur für die Figuren; der Analysenator bleibt immer im Krelantis-Kleid.
    readonly property bool clear: viewModel.figure && viewModel.clearView

    width: 900
    height: 680
    minimumWidth: 480
    minimumHeight: 480
    visible: true
    title: "Acroamatic Vril Impostator"
    color: clear ? "#eef1f4" : theme.background

    Ui.Theme {
        id: theme
        family: "violet"
        // Die Vorgaben nennen Windows-Schriften; hier die des Systems.
        application: ({ fontFamily: Qt.application.font.family, displayFontFamily: Qt.application.font.family,
                        monoFontFamily: "Menlo" })
        effects: Ui.EffectSettings {
            profile: Ui.EffectSettings.Cinematic
            gridMode: Ui.EffectSettings.GridGpu
            ambientEnabled: true
            ambientDynamic: true
            bloomEnabled: true
            bloomIntensity: 0.9
            bloomRadius: 14
            bloomResolution: 0.5
            crtEnabled: true
            panelCrtEnabled: true
            interferenceMode: Ui.EffectSettings.InterferenceIndependent
            continuousEffectsEnabled: true
            continuousInterferenceEnabled: false
            continuousNoiseEnabled: true
            continuousNoiseAmount: 0.035
        }
    }

    Ui.UiSceneEffects {
        anchors.fill: parent
        visible: !window.clear
        theme: theme
    }

    Ui.UiGrid {
        anchors.fill: parent
        visible: !window.viewModel.figure
        theme: theme
    }

    Loader {
        anchors.fill: parent
        sourceComponent: window.viewModel.figure ? figure : analysenator
    }

    Component {
        id: figure
        FigureView {
            theme: theme
            viewModel: window.viewModel
            onMenuRequested: position => menu.popup(position.x, position.y)
        }
    }

    Component {
        id: analysenator
        Analysenator {
            theme: theme
            viewModel: window.viewModel
            onMenuRequested: position => menu.popup(position.x, position.y)
        }
    }

    DisplayMenu {
        id: menu
        objectName: "displayMenu"
        parent: window.contentItem
        theme: theme
        viewModel: window.viewModel
    }

    Shortcut {
        sequence: "K"
        onActivated: window.viewModel.clearView = !window.viewModel.clearView
    }

    Shortcut {
        sequence: "Space"
        onActivated: menu.popup(window.width / 2, window.height / 2)
    }
}
