pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Wayland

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
    readonly property var activeToplevel: ToplevelManager.activeToplevel
    readonly property var fallbackWindow: HyprlandWindowState.biggestWindowForWorkspace(root.activeWorkspaceId)
    readonly property var displayWindow: root.focusedMonitor && HyprlandWindowState.activeWindow
        ? HyprlandWindowState.activeWindow
        : root.fallbackWindow
    readonly property string displayName: AppIdentity.displayNameFor(root.displayWindow)
    readonly property string primaryText: AppIdentity.primaryTextFor(root.displayWindow)
    readonly property string identifierText: {
        const identifier = (root.focusedMonitor ? root.activeToplevel?.appId : "")
            || root.displayWindow?.appId
            || root.displayWindow?.initialClass
            || root.displayWindow?.class
            || ""
        if (identifier.length > 0)
            return identifier
        return `workspace ${root.activeWorkspaceId}`
    }
    readonly property string iconName: AppIdentity.guessIcon(root.displayWindow?.class || root.displayWindow?.appId || root.displayWindow?.initialClass || "")
    readonly property int cardPaddingX: 10
    readonly property int cardPaddingY: 0
    readonly property int cardRadius: Variables.radiusMd

    implicitWidth: Math.min(260, contentRow.implicitWidth + (root.cardPaddingX * 2))
    implicitHeight: Math.max(25, contentRow.implicitHeight + (root.cardPaddingY * 2))

    RectangularShadow {
        anchors.fill: cardSurface
        radius: cardSurface.radius
        blur: 5
        spread: 0
        offset: Qt.vector2d(0, 5)
        color: Qt.alpha(Theme.shadow, 0.14)
        cached: true
    }

    Rectangle {
        id: cardSurface
        anchors.fill: parent
        radius: root.cardRadius
        color: Qt.alpha(Theme.primarySoft, 0.28)
    }

    RowLayout {
        id: contentRow
        anchors.fill: parent
        anchors.leftMargin: root.cardPaddingX
        anchors.rightMargin: root.cardPaddingX
        anchors.topMargin: root.cardPaddingY
        anchors.bottomMargin: root.cardPaddingY
        spacing: 7

        ShellIcon {
            Layout.alignment: Qt.AlignVCenter
            implicitSize: 18
            iconName: root.displayWindow ? root.iconName : "desktop-symbolic"
            colorize: false
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: -2

            Text {
                Layout.fillWidth: true
                text: root.primaryText
                color: Theme.primaryContainerForeground
                font.pixelSize: 11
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
