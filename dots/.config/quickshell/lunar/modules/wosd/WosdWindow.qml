pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../../core"
import "../../theme"

PanelWindow {
    id: root

    required property var screenModel

    readonly property string screenMonitorName: Hyprland.monitorFor(screenModel)?.name || ""
    readonly property string wosdFontFamily: Fonts.wosdFamily

    property bool showing: false
    property int displayedWorkspaceId: 0

    screen: screenModel
    visible: showing && ConfigStore.options.ui.showWosd
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.namespace: "quickshell:wosd"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        right: true
        bottom: true
        left: true
    }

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
        id: stage

        anchors.fill: parent

        Item {
            id: badge

            width: Math.min(root.width * 0.34, 260)
            height: Math.min(root.height * 0.24, 220)
            anchors.centerIn: parent
            opacity: 0
            scale: 0.78
            y: 24

            Text {
                id: mainText

                anchors.centerIn: parent
                text: root.displayedWorkspaceId
                color: Qt.alpha(Theme.secondary, 0.18)

                font.family: root.wosdFontFamily
                font.pixelSize: Math.min(root.width, root.height) * 0.36
                font.weight: Font.Normal
                renderType: Text.NativeRendering
                style: Text.Outline
                styleColor: Qt.alpha(Theme.primary, 0.82)
            }
        }
    }

    SequentialAnimation {
        id: pulseAnimation

        ScriptAction {
            script: {
                root.showing = true
                badge.opacity = 0
                badge.scale = 0.78
                badge.y = 24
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
                property: "y"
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
                property: "y"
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
