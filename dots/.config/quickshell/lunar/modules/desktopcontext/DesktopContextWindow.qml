pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../../components/nav"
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
            icon: "wallpaper",
            action: () => {
                CommandCenterState.openOnMonitor("wallpapers", root.screenMonitorName)
            }
        },
        {
            id: "clipboard",
            label: "Clipboard",
            icon: "clipboard",
            action: () => {
                CommandCenterState.openOnMonitor("clipboard", root.screenMonitorName)
            }
        },
        {
            id: "keybinds",
            label: "Keybinds",
            icon: "preferences-desktop-keyboard-symbolic",
            action: () => {
                Quickshell.execDetached(["xdg-open", Paths.hyprKeybindsFile])
            }
        },
        {
            id: "customize",
            label: "Customize",
            icon: "settings",
            action: () => {
                CommandCenterState.openOnMonitor("settings", root.screenMonitorName)
            }
        },
                {
            id: "apps",
            label: "Apps",
            icon: "apps",
            action: () => {
                CommandCenterState.openOnMonitor("apps", root.screenMonitorName)
            }
        },
    ]

    property real pointerX: width * 0.5
    property real pointerY: height * 0.5
    property bool dotVisible: false
    property bool menuOpen: false
    property real menuAnchorX: 0
    property real menuAnchorY: 0
    property int currentActionIndex: -1
    property real driftX: 0
    property real driftY: 0
    readonly property real motionStrength: Math.sqrt((driftX * driftX) + (driftY * driftY))

    readonly property real dotSize: 16
    readonly property real orbitSize: 35
    readonly property real driftLimit: Math.max(5, (orbitSize - dotSize) / 2 - 1)
    readonly property real driftResponse: 1.2
    readonly property real orbitFollowVelocity: 780
    readonly property real orbitFollowDuration: 240
    readonly property real orbitScaleVelocity: 1.5
    readonly property real orbitScaleDuration: 280
    readonly property real dotFollowVelocity: 1050
    readonly property real dotFollowDuration: 180
    readonly property real menuFollowVelocity: 880
    readonly property real menuFollowDuration: 120
    readonly property real menuWidth: 200
    readonly property real menuHeight: (root.menuEntries.length * 34) + 18
    readonly property real orbitTargetX: Math.max(12, Math.min(root.width - orbitSize - 12, root.pointerX - (orbitSize / 2)))
    readonly property real orbitTargetY: Math.max(12, Math.min(root.height - orbitSize - 12, root.pointerY - (orbitSize / 2)))
    readonly property real dotTargetX: Math.max(12, Math.min(root.width - dotSize - 12, root.pointerX - (dotSize / 2) + root.driftX))
    readonly property real dotTargetY: Math.max(12, Math.min(root.height - dotSize - 12, root.pointerY - (dotSize / 2) + root.driftY))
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

    Connections {
        target: DesktopContextState
        function onRequestClose() {
            root.closeMenu()
        }
    }

    function closeMenu() {
        root.menuOpen = false
        root.currentActionIndex = -1
        root.driftX = 0
        root.driftY = 0
    }

    function pointerInsideMenu(mouseX, mouseY) {
        return root.menuOpen
            && mouseX >= morphRoot.x
            && mouseX <= morphRoot.x + morphRoot.width
            && mouseY >= morphRoot.y
            && mouseY <= morphRoot.y + morphRoot.height
    }

    function triggerAction(index) {
        if (index < 0 || index >= root.menuEntries.length)
            return

        const entry = root.menuEntries[index]
        root.closeMenu()
        root.dotVisible = false
        fadeOutTimer.stop()
        showPulseTimer.stop()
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

    Timer {
        id: recenterTimer
        interval: 90
        repeat: false
        onTriggered: {
            if (!root.menuOpen) {
                root.driftX = 0
                root.driftY = 0
            }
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
            const deltaX = mouse.x - root.pointerX
            const deltaY = mouse.y - root.pointerY
            root.pointerX = mouse.x
            root.pointerY = mouse.y
            root.driftX = Math.max(-root.driftLimit, Math.min(root.driftLimit, deltaX * root.driftResponse))
            root.driftY = Math.max(-root.driftLimit, Math.min(root.driftLimit, deltaY * root.driftResponse))
            root.dotVisible = true
            fadeOutTimer.restart()
            if (!root.menuOpen)
                showPulseTimer.restart()
            if (!root.menuOpen)
                recenterTimer.restart()
        }

        onExited: {
            if (!root.menuOpen) {
                root.dotVisible = false
                root.driftX = 0
                root.driftY = 0
            }
        }

        onPressed: mouse => {
            root.pointerX = mouse.x
            root.pointerY = mouse.y

            if (root.pointerInsideMenu(mouse.x, mouse.y) && mouse.button === Qt.LeftButton) {
                mouse.accepted = false
                return
            }

            if (mouse.button === Qt.RightButton) {
                root.menuAnchorX = mouse.x
                root.menuAnchorY = mouse.y
                root.menuOpen = !root.menuOpen
                root.dotVisible = true
                root.currentActionIndex = -1
                root.driftX = 0
                root.driftY = 0
                fadeOutTimer.stop()
                showPulseTimer.stop()
                recenterTimer.stop()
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
        id: orbitRoot

        x: root.orbitTargetX
        y: root.orbitTargetY
        width: root.orbitSize
        height: root.orbitSize
        opacity: root.dotVisible && !root.menuOpen ? 1 : 0
        visible: opacity > 0.001
        z: 1
        scale: root.menuOpen ? 1 : Math.min(1.12, 1 + (root.motionStrength / 70))

        Behavior on x {
            SmoothedAnimation {
                velocity: root.orbitFollowVelocity
                duration: root.orbitFollowDuration
            }
        }

        Behavior on y {
            SmoothedAnimation {
                velocity: root.orbitFollowVelocity
                duration: root.orbitFollowDuration
            }
        }

        Behavior on scale {
            SmoothedAnimation {
                velocity: root.orbitScaleVelocity
                duration: root.orbitScaleDuration
            }
        }

        Behavior on opacity {
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: Qt.alpha(Theme.primarySoft, 0.87)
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
            SmoothedAnimation {
                velocity: root.menuOpen ? root.menuFollowVelocity : root.dotFollowVelocity
                duration: root.menuOpen ? root.menuFollowDuration : root.dotFollowDuration
            }
        }

        Behavior on y {
            SmoothedAnimation {
                velocity: root.menuOpen ? root.menuFollowVelocity : root.dotFollowVelocity
                duration: root.menuOpen ? root.menuFollowDuration : root.dotFollowDuration
            }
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
                ? Qt.alpha(Theme.surfaceContainerHigh, 0.18)
                : Qt.alpha(Theme.primarySoft, 0.86)
            border.width: root.menuOpen ? 1 : 0
            border.color: Qt.alpha(Theme.outlineSoft, root.menuOpen ? 0.1 : 0)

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

        Rectangle {
            id: hoverPill

            readonly property real itemHeight: 34
            readonly property real itemSpacing: 0
            readonly property real columnMargin: 10

            x: columnMargin
            y: columnMargin + (root.currentActionIndex < 0 ? 0 : root.currentActionIndex * (itemHeight + itemSpacing))
            width: morphRoot.width - columnMargin * 2
            height: itemHeight
            radius: Variables.radiusLg
            color: Qt.alpha(Theme.primaryContainer, 0.58)
            border.width: 1
            border.color: Qt.alpha(Theme.primarySoft, 0.32)
            opacity: root.menuOpen && root.currentActionIndex >= 0 ? 1 : 0
            visible: opacity > 0.001
            z: 0

            Behavior on y {
                SmoothedAnimation {
                    velocity: 600
                    duration: 360
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on opacity {
                NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Variables.spaceSm + 2
            spacing: 0
            visible: root.menuOpen
            opacity: root.menuOpen ? 1 : 0
            z: 1

            Behavior on opacity {
                NumberAnimation { duration: 170; easing.type: Easing.OutCubic }
            }

            Repeater {
                model: root.menuEntries

                delegate: Rectangle {
                    required property int index
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: Variables.radiusLg
                    color: "transparent"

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
                        anchors.leftMargin: Variables.spaceMd
                        anchors.rightMargin: Variables.spaceMd
                        spacing: 10

                        ShellIcon {
                            Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                            implicitSize: 16
                            iconName: modelData.icon
                            iconColor: root.currentActionIndex === index
                                ? Theme.primary
                                : Qt.alpha(Theme.surfaceForeground, 0.8)

                            Behavior on iconColor {
                                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.label
                            color: Theme.backgroundForeground
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            renderType: Text.NativeRendering
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}
