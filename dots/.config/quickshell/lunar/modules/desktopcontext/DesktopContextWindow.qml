pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../../core"
import "../../theme"

PanelWindow {
    id: root

    required property var screenModel

    readonly property string screenMonitorName: Hyprland.monitorFor(screenModel)?.name || ""
    readonly property var menuEntries: [
        {
            id: "wallpaper",
            label: "Wallpaper",
            subtitle: "Open wallpaper page",
            action: () => {
                CommandCenterState.openOnMonitor("wallpapers", root.screenMonitorName)
            }
        },
        {
            id: "clipboard",
            label: "Clipboard",
            subtitle: "Recent snippets",
            action: () => {
                CommandCenterState.openOnMonitor("clipboard", root.screenMonitorName)
            }
        },
        {
            id: "keybinds",
            label: "Keybinds",
            subtitle: "Open bindings file",
            action: () => {
                Quickshell.execDetached(["xdg-open", Paths.hyprKeybindsFile])
            }
        },
        {
            id: "customize",
            label: "Customize",
            subtitle: "Open settings page",
            action: () => {
                CommandCenterState.openOnMonitor("settings", root.screenMonitorName)
            }
        }
    ]

    property real pointerX: width * 0.5
    property real pointerY: height * 0.5
    property bool dotVisible: false
    property bool menuOpen: false
    property real menuAnchorX: 0
    property real menuAnchorY: 0
    property int currentActionIndex: -1

    readonly property real dotSize: 18
    readonly property real menuWidth: 244
    readonly property real menuHeight: 202
    readonly property real dotTargetX: Math.max(12, Math.min(root.width - dotSize - 12, root.pointerX - (dotSize / 2)))
    readonly property real dotTargetY: Math.max(12, Math.min(root.height - dotSize - 12, root.pointerY - (dotSize / 2)))
    readonly property real menuTargetX: {
        const preferred = root.menuAnchorX - 18
        return Math.max(18, Math.min(root.width - root.menuWidth - 18, preferred))
    }
    readonly property real menuTargetY: {
        const preferred = root.menuAnchorY - 18
        return Math.max(18, Math.min(root.height - root.menuHeight - 18, preferred))
    }

    screen: screenModel
    color: "transparent"
    focusable: false
    exclusiveZone: 0
    aboveWindows: false
    WlrLayershell.namespace: "quickshell:desktop-context"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        right: true
        bottom: true
        left: true
    }

    function closeMenu() {
        root.menuOpen = false
        root.currentActionIndex = -1
    }

    function triggerAction(index) {
        if (index < 0 || index >= root.menuEntries.length)
            return

        const entry = root.menuEntries[index]
        root.closeMenu()
        root.dotVisible = false
        root.fadeOutTimer.stop()
        root.showPulseTimer.stop()
        entry.action()
    }

    Timer {
        id: fadeOutTimer
        interval: 80
        repeat: false
        onTriggered: {
            if (!root.menuOpen)
                root.dotVisible = false
        }
    }

    Timer {
        id: showPulseTimer
        interval: 90
        repeat: false
        onTriggered: {
            if (!root.menuOpen)
                root.dotVisible = true
        }
    }

    MouseArea {
        id: tracker

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        propagateComposedEvents: false
        cursorShape: Qt.ArrowCursor

        onPositionChanged: mouse => {
            root.pointerX = mouse.x
            root.pointerY = mouse.y
            root.dotVisible = true
            fadeOutTimer.restart()
            if (!root.menuOpen)
                showPulseTimer.restart()
        }

        onExited: {
            if (!root.menuOpen)
                root.dotVisible = false
        }

        onPressed: mouse => {
            root.pointerX = mouse.x
            root.pointerY = mouse.y

            if (mouse.button === Qt.RightButton) {
                root.menuAnchorX = mouse.x
                root.menuAnchorY = mouse.y
                root.menuOpen = !root.menuOpen
                root.dotVisible = true
                root.currentActionIndex = -1
                fadeOutTimer.stop()
                showPulseTimer.stop()
                mouse.accepted = true
                return
            }

            if (root.menuOpen) {
                root.closeMenu()
                fadeOutTimer.restart()
                mouse.accepted = true
                return
            }

            mouse.accepted = false
        }
    }

    Item {
        id: morphRoot

        x: root.menuOpen ? root.menuTargetX : root.dotTargetX
        y: root.menuOpen ? root.menuTargetY : root.dotTargetY
        width: root.menuOpen ? root.menuWidth : root.dotSize
        height: root.menuOpen ? root.menuHeight : root.dotSize
        opacity: root.dotVisible || root.menuOpen ? 1 : 0
        visible: opacity > 0.001
        z: 2

        Behavior on x {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }

        Behavior on y {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }

        Behavior on width {
            NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
        }

        Behavior on height {
            NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
        }

        Behavior on opacity {
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }

        Rectangle {
            id: shell

            anchors.fill: parent
            radius: root.menuOpen ? 28 : width / 2
            color: root.menuOpen
                ? Qt.alpha(Theme.surfaceContainerHigh, 0.88)
                : Qt.alpha(Theme.primaryContainer, 0.76)
            border.width: root.menuOpen ? 1 : 0
            border.color: Qt.alpha(Theme.outlineSoft, root.menuOpen ? 0.56 : 0)

            Behavior on radius {
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }

            layer.enabled: true
            layer.smooth: true
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: shell.radius - 1
            color: "transparent"
            border.width: root.menuOpen ? 1 : 0
            border.color: Qt.alpha(Theme.surfaceBright, 0.12)

            Behavior on radius {
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 6
            visible: root.menuOpen
            opacity: root.menuOpen ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 170; easing.type: Easing.OutCubic }
            }

            Repeater {
                model: root.menuEntries

                delegate: Rectangle {
                    required property int index
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    radius: 18
                    color: root.currentActionIndex === index
                        ? Qt.alpha(Theme.primaryContainer, 0.58)
                        : "transparent"
                    border.width: root.currentActionIndex === index ? 1 : 0
                    border.color: Qt.alpha(Theme.primarySoft, 0.32)

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onEntered: root.currentActionIndex = index
                        onExited: {
                            if (root.currentActionIndex === index)
                                root.currentActionIndex = -1
                        }
                        onClicked: root.triggerAction(index)
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 8
                            Layout.preferredHeight: 8
                            radius: 4
                            color: root.currentActionIndex === index
                                ? Theme.primary
                                : Qt.alpha(Theme.surfaceForeground, 0.5)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            Text {
                                text: modelData.label
                                color: Theme.backgroundForeground
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }

                            Text {
                                text: modelData.subtitle
                                color: Theme.surfaceForeground
                                opacity: 0.72
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }
    }
}
