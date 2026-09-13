pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../.."
import "../../theme"

PanelWindow {
    id: root

    required property var screenModel

    readonly property string screenMonitorName: Hyprland.monitorFor(screenModel)?.name || ""
    readonly property string wosdFontFamily: Fonts.wosdFamily

    property bool showing: false
    property int displayedWorkspaceId: 0

    // Derive font size from screen dimensions, not window dimensions
    readonly property real screenW: root.screen?.width ?? 1920
    readonly property real screenH: root.screen?.height ?? 1080
    readonly property real wosdFontSize: Math.min(screenW, screenH) * 0.36

    // Content dimensions with animation headroom
    // Scale: OutBack overshoot ~1.08 + exit 1.04 → 1.14× covers both
    // Vertical: y offset range (24 below + 16 above = 40px) + 16px breathing room
    readonly property real contentW: Math.max(mainText.implicitWidth * 1.14 + 32, 80)
    readonly property real contentH: Math.max(mainText.implicitHeight * 1.14 + 56, 80)

    screen: screenModel
    visible: showing && ConfigStore.options.ui.showWosd
    color: "transparent"
    exclusiveZone: 0

    // Complete input pass-through — purely visual, never intercepts pointer events
    mask: Region { item: null }

    WlrLayershell.namespace: "quickshell:wosd"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // Content-sized surface, centered by compositor (no anchors)
    implicitWidth: contentW
    implicitHeight: contentH

    Connections {
        target: WosdState

        function onPulseChanged() {
            if (!WosdState.workspaceId)
                return

            if (WosdState.targetMonitorName
                && WosdState.targetMonitorName !== root.screenMonitorName) {
                return
            }

            root.displayedWorkspaceId = WosdState.workspaceId
            pulseAnimation.restart()
        }
    }

    Item {
        id: badge

        property real yOffset: 24

        width: mainText.implicitWidth
        height: mainText.implicitHeight
        x: (root.width - width) / 2
        y: (root.height - height) / 2 + yOffset
        opacity: 0
        scale: 0.78

        Text {
            id: mainText

            anchors.centerIn: parent
            text: root.displayedWorkspaceId
            color: Qt.alpha(Theme.secondary, 0.18)

            font.family: root.wosdFontFamily
            font.pixelSize: root.wosdFontSize
            font.weight: Font.Normal
            renderType: Text.NativeRendering
            style: Text.Outline
            styleColor: Qt.alpha(Theme.primary, 0.82)
        }
    }

    SequentialAnimation {
        id: pulseAnimation

        ScriptAction {
            script: {
                root.showing = true
                badge.opacity = 0
                badge.scale = 0.78
                badge.yOffset = 24
            }
        }

        ParallelAnimation {
            NumberAnimation {
                target: badge
                property: "opacity"
                to: 1
                duration: 170
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: badge
                property: "scale"
                to: 1
                duration: 260
                easing.type: Easing.OutBack
                easing.overshoot: 0.75
            }

            NumberAnimation {
                target: badge
                property: "yOffset"
                to: 0
                duration: 240
                easing.type: Easing.OutCubic
            }
        }

        PauseAnimation {
            duration: 80
        }

        ParallelAnimation {
            NumberAnimation {
                target: badge
                property: "opacity"
                to: 0
                duration: 260
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: badge
                property: "scale"
                to: 1.04
                duration: 260
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: badge
                property: "yOffset"
                to: -16
                duration: 280
                easing.type: Easing.OutCubic
            }
        }

        ScriptAction {
            script: root.showing = false
        }
    }
}
