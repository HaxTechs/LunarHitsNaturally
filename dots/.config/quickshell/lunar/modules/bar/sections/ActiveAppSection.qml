pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

import "../../../components/nav"
import "../../../core"
import "../../../theme"

Item {
    id: root

    required property var screenModel

    readonly property var hyprMonitor: Hyprland.monitorFor(root.screenModel)
    readonly property string monitorName: root.hyprMonitor?.name || ""
    readonly property int activeWorkspaceId: root.hyprMonitor?.activeWorkspace?.id || 1
    readonly property bool focusedMonitor: Hyprland.focusedMonitor?.name === root.monitorName
    readonly property var fallbackWindow: HyprlandWindowState.biggestWindowForWorkspace(root.activeWorkspaceId)
    readonly property var displayWindow: root.focusedMonitor && HyprlandWindowState.activeWindow
        ? HyprlandWindowState.activeWindow
        : root.fallbackWindow
    readonly property string displayName: AppIdentity.displayNameFor(root.displayWindow)
    readonly property string primaryText: AppIdentity.primaryTextFor(root.displayWindow)
    readonly property string identifierText: {
        const identifier = AppIdentity.identifierFor(root.displayWindow)
        if (identifier.length > 0)
            return identifier
        return `workspace ${root.activeWorkspaceId}`
    }
    readonly property string iconName: AppIdentity.guessIcon(root.displayWindow?.class || root.displayWindow?.appId || root.displayWindow?.initialClass || "")

    implicitWidth: Math.min(260, contentRow.implicitWidth)
    implicitHeight: Math.max(32, contentRow.implicitHeight)

    RowLayout {
        id: contentRow
        anchors.fill: parent
        spacing: 10

        ShellIcon {
            Layout.alignment: Qt.AlignVCenter
            implicitSize: 22
            iconName: root.displayWindow ? root.iconName : "desktop-symbolic"
            colorize: false
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: -1

            Text {
                Layout.fillWidth: true
                text: root.primaryText
                color: Theme.backgroundForeground
                font.pixelSize: 12
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                wrapMode: Text.NoWrap
                renderType: Text.NativeRendering
            }

            Text {
                Layout.fillWidth: true
                text: root.identifierText
                color: Theme.surfaceForeground
                opacity: 0.74
                font.pixelSize: 10
                elide: Text.ElideRight
                wrapMode: Text.NoWrap
                renderType: Text.NativeRendering
            }
        }
    }
}
