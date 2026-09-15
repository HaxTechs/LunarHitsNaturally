pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    default property alias content: animatedContainer.data

    // ---------- Animation tuning (matching DynamicShape philosophy) ----------
    property int animationDuration: 420
    property int exitDuration: 220
    property real bounceOvershoot: 1.38
    property real positionOvershoot: 1.15
    property int openEasing: Easing.OutBack
    property int closeEasing: Easing.InCubic

    // Vertical travel distance: default starts 120px above resting spot (off-screen above the bar)
    property real startYOffset: -120
    property int transformOrigin: Item.Center

    implicitWidth: animatedContainer.implicitWidth
    implicitHeight: animatedContainer.implicitHeight
    height: implicitHeight

    signal opened()
    signal exitFinished()

    function dismiss() {
        if (exitAnim.running) return;
        entranceAnim.stop();
        exitAnim.restart();
    }

    Item {
        id: animatedContainer
        width: root.width
        implicitHeight: childrenRect.height
        height: implicitHeight
        transformOrigin: root.transformOrigin

        // Start state: completely off-screen, scale 0, and transparent
        scale: 0.0
        opacity: 0.0
        y: root.startYOffset

        ParallelAnimation {
            id: entranceAnim
            running: true
            onFinished: root.opened()

            NumberAnimation {
                target: animatedContainer
                property: "scale"
                from: 0.0
                to: 1.0
                duration: root.animationDuration
                easing.type: root.openEasing
                easing.overshoot: root.bounceOvershoot
            }

            NumberAnimation {
                target: animatedContainer
                property: "y"
                from: root.startYOffset
                to: 0
                duration: root.animationDuration
                easing.type: root.openEasing
                easing.overshoot: root.positionOvershoot
            }

            NumberAnimation {
                target: animatedContainer
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: Math.round(root.animationDuration * 0.45)
                easing.type: Easing.OutCubic
            }
        }

        ParallelAnimation {
            id: exitAnim
            running: false
            onFinished: root.exitFinished()

            NumberAnimation {
                target: animatedContainer
                property: "scale"
                to: 0.75
                duration: root.exitDuration
                easing.type: root.closeEasing
            }

            NumberAnimation {
                target: animatedContainer
                property: "y"
                to: root.startYOffset > 0 ? 30 : -35
                duration: root.exitDuration
                easing.type: root.closeEasing
            }

            NumberAnimation {
                target: animatedContainer
                property: "opacity"
                to: 0.0
                duration: root.exitDuration
                easing.type: Easing.OutCubic
            }
        }
    }
}
