pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "shapes"
import "nav"
import "../theme"

Item {
    id: root

    property real from: 0.0
    property real to: 1.0
    property real value: 0.5
    property real stepSize: 0.0
    property string iconName: ""
    property bool showIcon: iconName !== ""
    property bool showPercentage: true
    property int percentageDecimals: 0
    property string shapeKey: "cookie12"

    property real trackHeight: 48
    property real thumbSize: 34
    readonly property real padding: Math.max(4, (root.trackHeight - root.thumbSize) / 2)

    property color trackColor: Qt.alpha(Theme.surfaceContainerHigh, 0.65)
    property color fillColor: Qt.alpha(Theme.primaryContainer, 0.88)
    property color thumbColor: Theme.primaryFixed
    property color textColor: Theme.primaryContainerForeground

    property bool interactive: true

    signal valueModified(real newValue)

    implicitWidth: 280
    implicitHeight: root.trackHeight

    property real directValue: root.value
    property real visualValue: (dragArea.pressed && root.interactive) ? directValue : root.value

    Behavior on visualValue {
        enabled: !dragArea.pressed
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    readonly property real visualRatio: {
        let span = root.to - root.from
        if (span <= 0)
            return 0.0
        return Math.max(0.0, Math.min(1.0, (root.visualValue - root.from) / span))
    }

    readonly property real availableWidth: Math.max(1, trackSurface.width - 2 * root.padding - root.thumbSize)
    readonly property real circumference: Math.max(1.0, root.thumbSize * Math.PI)
    readonly property real thumbTravelDistance: root.visualRatio * root.availableWidth
    readonly property real thumbRotation: (thumbTravelDistance / root.circumference) * 360

    Rectangle {
        id: trackSurface
        anchors.fill: parent
        radius: height / 2
        color: root.trackColor
        clip: true

        Behavior on color { ColorAnimation { duration: 180 } }

        // Progressive active fill
        Rectangle {
            id: activeFill
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            radius: height / 2
            color: root.fillColor
            width: root.visualRatio <= 0.001
                ? 0
                : Math.min(parent.width, thumb.x + thumb.width + root.padding)
            visible: width > 0

            Behavior on color { ColorAnimation { duration: 180 } }
        }

        // Left anchored indicator: Icon + Percentage text installed at the beginning of the bar
        Row {
            id: startIndicator
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            z: 1

            ShellIcon {
                id: iconItem
                visible: root.showIcon && root.iconName !== ""
                anchors.verticalCenter: parent.verticalCenter
                iconName: root.iconName
                implicitSize: 18
                iconColor: root.textColor

                Behavior on iconColor { ColorAnimation { duration: 180 } }
            }

            Text {
                id: percentItem
                visible: root.showPercentage
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    let pct = root.visualRatio * 100
                    return (root.percentageDecimals > 0 ? pct.toFixed(root.percentageDecimals) : Math.round(pct)) + "%"
                }
                color: root.textColor
                font.pixelSize: 13
                font.weight: Font.DemiBold
                renderType: Text.NativeRendering

                Behavior on color { ColorAnimation { duration: 180 } }
            }
        }

        // Material 3 12-sided Cookie Rotating Thumb
        Item {
            id: thumb
            z: 2
            y: (trackSurface.height - height) / 2
            x: root.padding + root.visualRatio * root.availableWidth
            width: root.thumbSize
            height: root.thumbSize
            scale: (dragArea.pressed && root.interactive) ? 1.08 : (dragArea.containsMouse ? 1.03 : 1.0)

            Behavior on scale {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.15
                }
            }

            MaterialShape {
                anchors.fill: parent
                shapeKey: root.shapeKey
                fillColor: root.thumbColor
                shapeRotation: root.thumbRotation
                insetRatio: 0.04
                preserveAspectRatio: true

                Behavior on fillColor { ColorAnimation { duration: 180 } }
            }
        }

        MouseArea {
            id: dragArea
            anchors.fill: parent
            hoverEnabled: root.interactive
            enabled: root.interactive
            cursorShape: Qt.PointingHandCursor

            function updateFromMouse(mouseX) {
                let leftBound = root.padding + root.thumbSize / 2
                let rightBound = trackSurface.width - root.padding - root.thumbSize / 2
                let range = rightBound - leftBound
                if (range <= 0)
                    return

                let ratio = (mouseX - leftBound) / range
                let clampedRatio = Math.max(0.0, Math.min(1.0, ratio))
                let targetValue = root.from + clampedRatio * (root.to - root.from)

                if (root.stepSize > 0) {
                    targetValue = Math.round((targetValue - root.from) / root.stepSize) * root.stepSize + root.from
                }
                targetValue = Math.max(root.from, Math.min(root.to, targetValue))

                root.directValue = targetValue
                root.valueModified(targetValue)
            }

            onPressed: mouse => updateFromMouse(mouse.x)
            onPositionChanged: mouse => {
                if (pressed) updateFromMouse(mouse.x)
            }
            onWheel: wheel => {
                let step = root.stepSize > 0 ? root.stepSize : ((root.to - root.from) * 0.05)
                let delta = wheel.angleDelta.y > 0 ? step : -step
                let targetValue = Math.max(root.from, Math.min(root.to, root.value + delta))
                root.directValue = targetValue
                root.valueModified(targetValue)
            }
        }
    }
}
