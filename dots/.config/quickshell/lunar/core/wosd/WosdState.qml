pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

import "../.."

Singleton {
    id: root

    readonly property int focusedWorkspaceId: Hyprland.focusedWorkspace?.id || 0
    readonly property string focusedMonitorName: Hyprland.focusedMonitor?.name || ""

    property int workspaceId: 0
    property string targetMonitorName: ""
    property int pulse: 0
    property bool initialized: false
    property int lastSeenWorkspaceId: 0

    function showWorkspace(workspaceId, monitorName) {
        if (!workspaceId || !ConfigStore.options.ui.showWosd)
            return

        root.workspaceId = workspaceId
        root.targetMonitorName = monitorName || root.focusedMonitorName || ""
        root.pulse += 1
    }

    onFocusedWorkspaceIdChanged: {
        if (!root.focusedWorkspaceId || !ConfigStore.options.ui.showWosd)
            return

        if (!root.initialized) {
            root.lastSeenWorkspaceId = root.focusedWorkspaceId
            root.initialized = true
            return
        }

        if (root.focusedWorkspaceId === root.lastSeenWorkspaceId)
            return

        root.lastSeenWorkspaceId = root.focusedWorkspaceId
        root.showWorkspace(root.focusedWorkspaceId, root.focusedMonitorName)
    }

    Component.onCompleted: {
        root.lastSeenWorkspaceId = root.focusedWorkspaceId
        root.initialized = true
    }
}
