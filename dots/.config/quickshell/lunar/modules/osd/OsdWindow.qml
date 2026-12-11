pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../.."
import "../../core/state"
import "../../theme"
import "."

PanelWindow {
    id: root

    required property var screenModel
    screen: screenModel

    readonly property string screenMonitorName: Hyprland.monitorFor(screenModel)?.name || (screenModel?.name ?? "")
    readonly property bool isTargetScreen: !OsdState.targetMonitorName || root.screenMonitorName === OsdState.targetMonitorName
    readonly property bool shouldShow: OsdState.active && root.isTargetScreen

    visible: root.shouldShow || cardWrapper.opacity > 0.005
    color: "transparent"
    exclusiveZone: 0

    WlrLayershell.namespace: "quickshell:osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        bottom: true
    }

    margins {
        bottom: 56
    }

    // Complete click-through — never intercepts pointer events or interrupts gaming/typing
    mask: Region { item: null }

    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight

    Item {
        id: cardWrapper
        anchors.fill: parent

        property real yOffset: root.shouldShow ? 0 : 20
        opacity: root.shouldShow ? 1 : 0
        scale: root.shouldShow ? 1 : 0.88

        transform: Translate {
            y: cardWrapper.yOffset
        }

        Behavior on opacity {
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 250; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
        Behavior on yOffset {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }

        OsdContent {
            id: content
            anchors.fill: parent
        }
    }
}
