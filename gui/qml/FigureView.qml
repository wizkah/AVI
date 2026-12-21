pragma ComponentBehavior: Bound
import QtQuick
import Avi.Scene 1.0
import krelantis.ui 1.0 as Ui

// Nur die Figur. Mit Effekten liegt sie im CRT-Signal über dem Raster, in klarer Sicht pur auf hellem Grund.
Item {
    id: view

    required property Ui.Theme theme
    required property var viewModel
    signal tapped(point position)
    signal doubleTapped(bool followsTap)

    Ui.UiSignalSurface {
        id: signalSurface
        objectName: "signalSurface"
        anchors.fill: parent
        theme: view.theme
        crtSignalEnabled: !view.viewModel.clearView
        backgroundColor: view.viewModel.clearView ? "#eef1f4" : view.theme.background

        Ui.UiGrid {
            anchors.fill: parent
            visible: !view.viewModel.clearView
            theme: view.theme
        }

        SceneItem {
            objectName: "scene"
            anchors.fill: parent
            shapeId: view.viewModel.display
            glow: view.viewModel.readings.auraGlow
            layer.enabled: true
            layer.samples: 4
            layer.smooth: true
            onTapped: position => view.tapped(position)
            onDoubleTapped: followsTap => view.doubleTapped(followsTap)
        }
    }
}
