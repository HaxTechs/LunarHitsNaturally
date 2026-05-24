pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../../components/clock"
import "../../core"
import "../../theme"

PanelWindow {
    id: root

    required property var screenModel

    screen: screenModel
    visible: ClockLabState.visible
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:clock-lab"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors {
        top: true
        right: true
        bottom: true
        left: true
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.scrim, 0.72)
        visible: root.visible
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.visible
        onClicked: ClockLabState.close()
    }

    Item {
        id: dialogContainer
        z: 1
        width: Math.min(root.width - 72, 720)
        height: Math.min(root.height - 72, 720)
        x: (root.width - width) / 2
        y: (root.height - height) / 2

        LunarCookieClock {
            id: previewClock
            anchors.centerIn: parent
            implicitSize: Math.min(parent.width, parent.height) * 0.78
            variant: "dial"
        }

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                ClockLabState.close()
                event.accepted = true
            }
        }
    }
}
