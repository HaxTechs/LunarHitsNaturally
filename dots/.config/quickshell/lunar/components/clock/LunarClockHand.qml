pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    required property real angle
    property real handLength: 100
    property real handThickness: 12
    property color handColor: "white"
    property real startOffset: 0

    anchors.fill: parent
    rotation: root.angle
    transformOrigin: Item.Center

    Behavior on rotation {
        RotationAnimation {
            direction: RotationAnimation.Clockwise
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: (parent.width / 2) + root.startOffset
        width: root.handLength
        height: root.handThickness
        radius: height / 2
        color: root.handColor
        antialiasing: true
    }
}
