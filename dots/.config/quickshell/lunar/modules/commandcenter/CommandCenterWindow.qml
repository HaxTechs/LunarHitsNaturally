pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../../core"
import "../../theme"
import "../bar"
import "."

PanelWindow {
    id: root

    required property var screenModel

    readonly property var barOptions: ConfigStore.options.bar
    readonly property string screenMonitorName: Hyprland.monitorFor(screenModel)?.name || ""
    readonly property real contentWidth: Math.min(720, Math.max(560, screen.width * 0.34))
    readonly property real contentHeight: Math.min(760, Math.max(620, screen.height * 0.74))

    screen: screenModel
    visible: CommandCenterState.visible && (!CommandCenterState.targetMonitorName || CommandCenterState.targetMonitorName === root.screenMonitorName)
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
                if (CommandCenterState.searchQuery.length > 0) {
                    CommandCenterState.clearSearch()
                } else {
                    CommandCenterState.close()
                }
                event.accepted = true
                return
            }

            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (CommandCenterState.currentPage === "apps" && content.topMatchingApp) {
                    content.topMatchingApp.execute()
                    CommandCenterState.close()
                    event.accepted = true
                    return
                }
            }

            if (event.text && event.text.length === 1 && event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab) {
                CommandCenterState.activateSearch()
                CommandCenterState.setSearchQuery(CommandCenterState.searchQuery + event.text)
                event.accepted = true
            }
        }
    }

    CommandCenterContent {
        id: content

        width: root.contentWidth
        height: root.contentHeight
        x: (root.width - width) / 2
        y: (root.height - height) / 2
    }
}
