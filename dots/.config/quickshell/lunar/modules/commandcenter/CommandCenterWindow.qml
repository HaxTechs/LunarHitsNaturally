pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

import "../../core"
import "../../theme"
import "../bar"
import "."

PanelWindow {
    id: root

    required property var screenModel

    readonly property var barOptions: ConfigStore.options.bar
    readonly property bool verticalBarMode: barOptions.position === "left" || barOptions.position === "right"
    readonly property real contentWidth: Math.min(720, Math.max(560, screen.width * 0.34))
    readonly property real contentHeight: Math.min(760, Math.max(620, screen.height * 0.74))

    screen: screenModel
    visible: CommandCenterState.visible
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:command-center"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        propagateComposedEvents: true

        onPressed: mouse => {
            const insideContent = mouse.x >= content.x
                && mouse.x <= content.x + content.width
                && mouse.y >= content.y
                && mouse.y <= content.y + content.height

            if (insideContent) {
                mouse.accepted = false
                return
            }

            CommandCenterState.close()
            mouse.accepted = true
        }
    }

    Item {
        anchors.fill: parent
        focus: root.visible

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                CommandCenterState.close()
                event.accepted = true
            }
        }
    }

    CommandCenterContent {
        id: content

        width: root.contentWidth
        height: root.contentHeight
        x: (root.width - width) / 2
        y: root.verticalBarMode
            ? Math.max(20, (root.height - height) / 2)
            : Math.max(20, root.height - height - BarMetrics.height - 20)
    }
}
