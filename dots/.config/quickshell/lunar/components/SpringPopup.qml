pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    default property alias content: animatedContainer.data

    // ---------- Animation tuning (matching DynamicShape philosophy) ----------
    property int animationDuration: 420
    property int exitDuration: 220
    property real bounceOvershoot: 1.15
    property int scaleEasing: Easing.OutBack
    property int positionEasing: Easing.OutCubic
    property int openEasing: scaleEasing
    property int closeEasing: Easing.InCubic

    // Vertical travel distance: default starts 120px above resting spot (off-screen above the bar)
    property real startYOffset: -120
    property int transformOrigin: Item.Center

    // Persistent state tracking
    property var notifData: null
    property bool hasEntered: notifData ? notifData.hasEntered : false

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

        // Start state: if already entered, immediately resting; otherwise off-screen, scale 0, transparent
        scale: root.hasEntered ? 1.0 : 0.0
        opacity: root.hasEntered ? 1.0 : 0.0
        y: root.hasEntered ? 0 : root.startYOffset

        ParallelAnimation {
            id: entranceAnim
            running: !root.hasEntered
            onFinished: {
                if (root.notifData) {
                    root.notifData.hasEntered = true;
                }
                root.hasEntered = true;
                root.opened();
            }

            NumberAnimation {
                target: animatedContainer
                property: "scale"
                from: 0.0
                to: 1.0
                duration: root.animationDuration
                easing.type: root.scaleEasing
                easing.overshoot: root.bounceOvershoot
            }

            NumberAnimation {
                target: animatedContainer
                property: "y"
                from: root.startYOffset
                to: 0
                duration: root.animationDuration
                easing.type: root.positionEasing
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
