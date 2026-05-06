pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland

import "../../../components/shapes"
import "../../../core"
import "../../../theme"

Item {
    id: root

    required property var screenModel
    property bool verticalMode: false

    readonly property var workspaceOptions: ConfigStore.options.bar.workspaces
    readonly property var hyprMonitor: Hyprland.monitorFor(root.screenModel)
    readonly property int workspacesShown: Math.max(1, root.workspaceOptions.shown || 8)
    readonly property int activeWorkspaceId: root.hyprMonitor?.activeWorkspace?.id || Hyprland.focusedWorkspace?.id || 1
    readonly property int workspaceGroup: Math.floor(Math.max(0, root.activeWorkspaceId - 1) / root.workspacesShown)
    readonly property int slotSize: root.verticalMode ? 20 : 18
    readonly property int shapeSize: root.verticalMode ? 35 : 35
    readonly property int activeShapeSize: root.verticalMode ? 32 : 35
    readonly property int spacing: root.verticalMode ? 7 : 9

    function workspaceIdAt(index) {
        return (root.workspaceGroup * root.workspacesShown) + index + 1
    }

    function workspaceExists(workspaceId) {
        return Hyprland.workspaces.values.some(workspace => workspace.id === workspaceId)
    }

    function activateWorkspace(workspaceId) {
        Hyprland.dispatch(`workspace ${workspaceId}`)
    }

    implicitWidth: root.verticalMode
        ? root.slotSize
        : (root.slotSize * root.workspacesShown) + (root.spacing * Math.max(0, root.workspacesShown - 1))
    implicitHeight: root.verticalMode
        ? (root.slotSize * root.workspacesShown) + (root.spacing * Math.max(0, root.workspacesShown - 1))
        : root.slotSize

    Column {
        anchors.centerIn: parent
        spacing: root.spacing
        visible: root.verticalMode

        Repeater {
            model: root.workspacesShown

            delegate: workspaceButton
        }
    }

    Row {
        anchors.centerIn: parent
        spacing: root.spacing
        visible: !root.verticalMode

        Repeater {
            model: root.workspacesShown

            delegate: workspaceButton
        }
    }

    Component {
        id: workspaceButton

        MouseArea {
            required property int index

            readonly property int workspaceId: root.workspaceIdAt(index)
            readonly property bool activeWorkspace: workspaceId === root.activeWorkspaceId
            readonly property bool occupiedWorkspace: root.workspaceExists(workspaceId)
            readonly property string resolvedShapeKey: activeWorkspace
                ? (root.workspaceOptions.activeShape || "pixelcircle")
                : occupiedWorkspace
                    ? (root.workspaceOptions.occupiedShape || "fan")
                    : (root.workspaceOptions.emptyShape || "arch")
            readonly property color resolvedColor: activeWorkspace
                ? Theme.primary
                : occupiedWorkspace
                    ? Qt.alpha(Theme.secondaryContainer, 0.96)
                    : Qt.alpha(Theme.surfaceContainerHighest, 0.72)
            readonly property color resolvedStroke: activeWorkspace
                ? Qt.alpha(Theme.primaryFixedForeground, 0.16)
                : occupiedWorkspace
                    ? Qt.alpha(Theme.secondaryContainerForeground, 0.12)
                    : Qt.alpha(Theme.outlineSoft, 0.08)
            readonly property int resolvedShapeSize: activeWorkspace ? root.activeShapeSize : root.shapeSize

            width: root.slotSize
            height: root.slotSize
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.activateWorkspace(workspaceId)

            Behavior on scale {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            scale: pressed ? 0.95 : containsMouse ? 1.05 : 1

            Item {
                anchors.centerIn: parent
                width: parent.resolvedShapeSize
                height: parent.resolvedShapeSize

                MaterialShape {
                    anchors.fill: parent
                    width: parent.width
                    height: parent.height
                    shapeKey: parent.parent.resolvedShapeKey
                    fillColor: parent.parent.resolvedColor
                    preserveAspectRatio: true
                }
            }

        }
    }
}
