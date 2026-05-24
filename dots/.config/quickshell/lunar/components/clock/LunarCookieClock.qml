pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../shapes"
import "../../theme"
import "."

Item {
    id: root

    property string variant: "dial"
    property bool showSecondHand: root.variant === "dial"
    property real implicitSize: 280
    property color shellColor: Qt.alpha(Theme.surfaceDim, 0.96)
    property color markerColor: Qt.alpha(Theme.primarySoft, 0.26)
    property color hourHandColor: Theme.primaryForeground
    property color minuteHandColor: Qt.alpha(Theme.primaryForeground, 0.92)
    property color secondHandColor: Qt.alpha(Theme.primaryFixed, 0.9)
    property color centerColor: Qt.alpha(Theme.primaryContainer, 0.92)
    readonly property bool compactMode: Math.min(root.width, root.height) < 40
    readonly property list<string> markerShapes: [
        "circle",
        "oval",
        "puffy",
        "arch",
        "fan",
        "gem",
        "diamond",
        "triangle",
        "bun",
        "ghostish",
        "square",
        "flower"
    ]

    property date currentDate: new Date()
    readonly property int hourValue: root.currentDate.getHours() % 12
    readonly property int minuteValue: root.currentDate.getMinutes()
    readonly property int secondValue: root.currentDate.getSeconds()
    readonly property real hourAngle: -90 + (360 / 12) * (root.hourValue + (root.minuteValue / 60))
    readonly property real minuteAngle: -90 + (360 / 60) * root.minuteValue
    readonly property real secondAngle: -90 + (360 / 60) * root.secondValue

    implicitWidth: implicitSize
    implicitHeight: implicitSize

    function refreshTime() {
        root.currentDate = new Date()
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.refreshTime()
    }

    MaterialShape {
        id: shellShape
        anchors.fill: parent
        shapeKey: "twelveSidedCookie"
        fillColor: root.shellColor
        insetRatio: 0
        preserveAspectRatio: true
    }

    Repeater {
        model: root.variant === "dial" && !root.compactMode ? 12 : 0

        delegate: Item {
            required property int index

            readonly property real markerAngle: (index * 30) - 90
            readonly property real markerDistance: root.width * 0.355
            readonly property real markerSize: root.width * 0.11
            readonly property real markerX: (root.width / 2) + Math.cos(markerAngle * Math.PI / 180) * markerDistance - (markerSize / 2)
            readonly property real markerY: (root.height / 2) + Math.sin(markerAngle * Math.PI / 180) * markerDistance - (markerSize / 2)

            x: markerX
            y: markerY
            width: markerSize
            height: markerSize

            MaterialShape {
                anchors.fill: parent
                shapeKey: root.markerShapes[index % root.markerShapes.length]
                fillColor: root.markerColor
                insetRatio: 0.06
                preserveAspectRatio: true
            }
        }
    }

    LunarClockHand {
        anchors.fill: parent
        angle: root.hourAngle
        handLength: root.width * 0.24
        handThickness: root.compactMode
            ? Math.max(3, root.width * 0.12)
            : Math.max(8, root.width * 0.075)
        handColor: root.hourHandColor
    }

    LunarClockHand {
        anchors.fill: parent
        angle: root.minuteAngle
        handLength: root.compactMode ? root.width * 0.31 : root.width * 0.34
        handThickness: root.compactMode
            ? Math.max(2, root.width * 0.06)
            : Math.max(5, root.width * 0.036)
        handColor: root.minuteHandColor
    }

    LunarClockHand {
        anchors.fill: parent
        visible: root.showSecondHand
        angle: root.secondAngle
        handLength: root.width * 0.39
        handThickness: Math.max(2, root.width * 0.012)
        handColor: root.secondHandColor
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.compactMode
            ? Math.max(3, root.width * 0.12)
            : Math.max(8, root.width * 0.07)
        height: width
        radius: width / 2
        color: root.centerColor
    }

    Rectangle {
        visible: root.variant === "badge" && !root.compactMode
        width: Math.max(10, root.width * 0.08)
        height: width
        radius: width / 2
        color: Qt.alpha(root.markerColor, 0.95)
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.82
    }
}
