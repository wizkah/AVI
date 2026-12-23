pragma ComponentBehavior: Bound
import QtQuick
import krelantis.ui 1.0 as Ui
import "FaqEntries.js" as NoticeTexts

Window {
    id: window

    required property var viewModel
    // Nur auf dem Desktop gesetzt; im Browser gibt es keinen Server.
    property var serverViewModel: null
    // Nur auf GitHub Pages: ein Menüpunkt erklärt, dass dies eine Demo ist.
    property bool demoNotice: false
    // Dauer der Begrüßung in Millisekunden; 0 lässt sie weg.
    property int splashDuration: 2200
    // "faq" oder "server" liegt über der gewählten Darstellung; der ViewModel-Zustand bleibt darunter erhalten.
    property string page: ""
    readonly property bool faqShown: page === "faq"
    readonly property bool figureShown: viewModel.figure && page === ""
    // Klare Sicht gibt es nur für die Figuren; alles andere bleibt immer im Krelantis-Kleid.
    readonly property bool clear: figureShown && viewModel.clearView

    width: 900
    height: 680
    // Im Browser gibt die Seite die Größe vor, auch auf schmalen Telefonen.
    minimumWidth: Qt.platform.os === "wasm" ? 0 : 480
    minimumHeight: Qt.platform.os === "wasm" ? 0 : 480
    visible: true
    title: "Acroamatic Vril Impostator"
    color: clear ? "#eef1f4" : theme.background

    // Bei den Figuren erscheint der Menü-Button nach einem Klick irgendwohin, ein weiterer Klick daneben versteckt ihn.
    property bool menuButtonShown: false
    readonly property bool menuButtonVisible: !figureShown || menuButtonShown

    function openMenu(): void {
        menuButtonShown = true // der Button bleibt neben dem offenen Menü stehen
        menu.popup(topBar.menuButton.x, topBar.menuButton.y + topBar.menuButton.height + 4)
    }

    Component.onCompleted: {
        // Alle drei Farben können mehr als die Voreinstellung: alles dazuschalten.
        for (const family of ["violet", "green", "amber"])
            for (const effect of ["streak", "flicker", "idleInterference", "alertInterference", "pulse", "lock",
                                  "depth", "material", "edgeRefraction", "grain", "measure", "focusSweep"])
                theme.effects.setCharacterEffectEnabled(family, effect, true)
    }

    Ui.Theme {
        id: theme
        objectName: "theme"
        // Jeder Analysenator hat seine Farbe: Vril grün, Kompass Amber.
        family: window.page !== "" || window.viewModel.figure ? "violet"
                : window.viewModel.display === "kompass" ? "amber" : "green"
        // Die Vorgaben nennen Windows-Schriften; unter macOS die des Systems.
        application: Qt.platform.os === "osx"
                     ? ({ fontFamily: Qt.application.font.family, displayFontFamily: Qt.application.font.family,
                          monoFontFamily: "Menlo" })
                     : ({})
        effects: Ui.EffectSettings {
            profile: Ui.EffectSettings.Cinematic
            gridMode: Ui.EffectSettings.GridGpu
            ambientEnabled: true
            ambientDynamic: true
            glowEnabled: true
            refractionEnabled: true
            scanlinesEnabled: true
            rollingBandEnabled: true
            transparencyEnabled: true
            dispersionEnabled: true
            parallaxEnabled: true
            bloomEnabled: true
            bloomStreakEnabled: true
            bloomIntensity: 0.9
            bloomRadius: 14
            bloomResolution: 0.5
            crtEnabled: true
            panelCrtEnabled: true
            interferenceMode: Ui.EffectSettings.InterferenceIndependent
            eventEffectsEnabled: true
            interferenceEnabled: true
            interferenceAmount: 0.8
            scanSweepEnabled: true
            continuousEffectsEnabled: true
            continuousScanSweepEnabled: true
            continuousInterferenceEnabled: false
            continuousNoiseEnabled: true
            continuousNoiseAmount: 0.035
        }
    }

    // Alles, was hinter den Panels liegt; dient zugleich als Glas-Hintergrund.
    Item {
        id: backdrop
        anchors.fill: parent

        Ui.UiSceneEffects {
            anchors.fill: parent
            visible: !window.clear
            theme: theme
        }

        Ui.UiGrid {
            anchors.fill: parent
            visible: !window.figureShown
            theme: theme
        }
    }

    HoverHandler {
        parent: window.contentItem
        onPointChanged: {
            if (hovered)
                theme.effects.parallaxInput = Qt.point(2 * point.position.x / window.width - 1,
                                                       2 * point.position.y / window.height - 1)
        }
        onHoveredChanged: {
            if (!hovered)
                theme.effects.parallaxInput = Qt.point(0, 0)
        }
    }

    Loader {
        anchors.fill: parent
        sourceComponent: window.page === "faq" ? faq
                         : window.page === "server" ? server
                         : window.page === "notice" ? notice
                         : window.viewModel.figure ? figure
                         : window.viewModel.display === "kompass" ? kompass : analysenator
    }

    Component {
        id: faq
        Faq {
            objectName: "faq"
            theme: theme
            backdrop: backdrop
        }
    }

    Component {
        id: notice
        Faq {
            objectName: "notice"
            theme: theme
            backdrop: backdrop
            entries: NoticeTexts.notice
        }
    }

    Component {
        id: server
        ServerPage {
            objectName: "server"
            theme: theme
            server: window.serverViewModel
            backdrop: backdrop
        }
    }

    Component {
        id: figure
        FigureView {
            theme: theme
            viewModel: window.viewModel
            // Ein Klick irgendwohin zeigt den Button, ein Klick daneben versteckt ihn wieder.
            onTapped: window.menuButtonShown = !window.menuButtonShown
            // Ein Doppelklick gilt nur der Figur: er nimmt das Umschalten des ersten Klicks zurück.
            onDoubleTapped: followsTap => {
                if (followsTap)
                    window.menuButtonShown = !window.menuButtonShown
            }
        }
    }

    Component {
        id: kompass
        Kompass {
            topInset: topBar.height
            theme: theme
            viewModel: window.viewModel
            backdrop: backdrop
        }
    }

    Component {
        id: analysenator
        Analysenator {
            topInset: topBar.height
            theme: theme
            viewModel: window.viewModel
            backdrop: backdrop
        }
    }

    TopBar {
        id: topBar
        width: parent.width
        z: 10
        theme: theme
        viewModel: window.viewModel
        choosing: window.page === ""
        shown: window.menuButtonVisible
        onMenuRequested: window.openMenu()
    }

    // Im Browser begrüßt schon die Ladeseite mit dem Stern.
    Loader {
        anchors.fill: parent
        z: 20
        active: window.splashDuration > 0 && Qt.platform.os !== "wasm"
        sourceComponent: Splash {
            objectName: "splash"
            theme: theme
            duration: window.splashDuration
        }
    }

    DisplayMenu {
        id: menu
        objectName: "displayMenu"
        parent: window.contentItem
        theme: theme
        viewModel: window.viewModel
        page: window.page
        serverAvailable: window.serverViewModel !== null
        noticeAvailable: window.demoNotice
        onPageRequested: page => window.page = page
        onDisplayChosen: window.page = ""
    }

    Shortcut {
        sequence: "K"
        onActivated: window.viewModel.clearView = !window.viewModel.clearView
    }

    Shortcut {
        sequence: "Space"
        onActivated: window.openMenu()
    }
}
