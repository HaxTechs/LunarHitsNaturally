pragma ComponentBehavior: Bound

import QtQuick
import "../../theme"

Item {
    id: root

    property bool running: false
    property bool indeterminate: false
    property real surfaceWidth: 100
    property real beamWidth: Math.max(65, root.surfaceWidth * 0.35)
    property real glareOpacity: indeterminate ? 0.42 : 0.32
    property color glareColor: Theme.primary

    onRunningChanged: {
        if (!running) {
            glareBeam.x = -root.beamWidth
        }
    }

    Rectangle {
        id: glareBeam
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: root.beamWidth
        x: -root.beamWidth
        opacity: root.glareOpacity

        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.00; color: "transparent" }
            GradientStop { position: 0.25; color: Qt.alpha(root.glareColor, 0.15) }
            GradientStop { position: 0.50; color: Qt.rgba(1, 1, 1, 0.65) }
            GradientStop { position: 0.75; color: Qt.alpha(root.glareColor, 0.15) }
            GradientStop { position: 1.00; color: "transparent" }
        }
    }

    SequentialAnimation {
        id: sweepAnim
        running: root.running
        loops: Animation.Infinite

        NumberAnimation {
            target: glareBeam
            property: "x"
            from: -root.beamWidth
            to: root.surfaceWidth + 20
            duration: root.indeterminate ? 1100 : 1350
            easing.type: Easing.InOutQuad
        }

        PauseAnimation {
            duration: root.indeterminate ? 180 : 1600
        }
    }
}
