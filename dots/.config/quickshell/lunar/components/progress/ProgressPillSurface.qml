pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects
import "../../theme"

Item {
    id: root

    property real radius: 12
    property bool active: false
    property bool completed: false
    property bool indeterminate: false
    property real progress: 0.0

    property color baseColor: Qt.alpha(Theme.primarySoft, 0.28)
    property color activeBorderColor: Qt.alpha(Theme.primary, 0.36)
    property color inactiveBorderColor: Qt.alpha(Theme.outlineVariant, 0.16)

    // Base surface capsule
    Rectangle {
        id: baseSurface
        anchors.fill: parent
        radius: root.radius
        color: root.baseColor
    }

    // Mask shape defining the exact rounded capsule boundary
    Rectangle {
        id: pillShapeMask
        anchors.fill: parent
        radius: root.radius
        color: "white"
        visible: false
    }

    // Dynamic visual layer (liquid fill + glare shimmer) masked to the exact pill curves
    Item {
        id: dynamicLayers
        anchors.fill: parent
        visible: root.active || root.completed
        layer.enabled: visible
        layer.smooth: true
        layer.effect: OpacityMask {
            maskSource: pillShapeMask
        }

        ProgressLiquidFill {
            id: liquidFill
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            surfaceWidth: root.width
            active: root.active
            completed: root.completed
            indeterminate: root.indeterminate
            progress: root.progress
        }

        ProgressGlareEffect {
            id: glareEffect
            anchors.fill: parent
            surfaceWidth: root.width
            running: root.active && !root.completed
            indeterminate: root.indeterminate
        }
    }

    // Reactive glassy border frame
    Rectangle {
        id: borderFrame
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: 1
        border.color: root.active
            ? root.activeBorderColor
            : root.inactiveBorderColor

        Behavior on border.color {
            ColorAnimation { duration: 250 }
        }
    }
}
