pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import "../.."
import "../../components/nav"
import "../../components/shapes"
import "../../theme"

PanelWindow {
    id: root

    required property var screenModel
    screen: screenModel

    readonly property string screenMonitorName: Hyprland.monitorFor(screenModel)?.name || ""
    readonly property bool isFocusedScreen: Hyprland.focusedMonitor?.name === root.screenMonitorName || !Hyprland.focusedMonitor

    property bool timerJustFinished: false

    // Show when timer is active or just completed, clock popup is closed, and on focused screen
    readonly property bool shouldShow: (LunarTimerState.isActive || root.timerJustFinished)
        && PopupState.activeShape !== "clock"
        && root.isFocusedScreen

    readonly property int remaining: LunarTimerState.remainingSeconds
    readonly property int hours: Math.floor(remaining / 3600)
    readonly property int minutes: Math.floor((remaining % 3600) / 60)
    readonly property int seconds: remaining % 60
    readonly property string timeDisplay: {
        if (root.timerJustFinished) return "00:00"
        const pad = v => v < 10 ? "0" + v : "" + v
        if (hours > 0) return `${hours}:${pad(minutes)}:${pad(seconds)}`
        return `${pad(minutes)}:${pad(seconds)}`
    }
    readonly property real progressElapsed: LunarTimerState.initialTotalSeconds > 0
        ? Math.max(0, Math.min(1, 1 - (LunarTimerState.remainingSeconds / LunarTimerState.initialTotalSeconds)))
        : 0

    Connections {
        target: LunarTimerState
        function onTimerCompleted() {
            root.timerJustFinished = true
            completionDismissTimer.restart()
        }
    }

    Timer {
        id: completionDismissTimer
        interval: 3500
        repeat: false
        onTriggered: {
            root.timerJustFinished = false
        }
    }

    visible: cardWrapper.opacity > 0.005
    color: "transparent"
    exclusiveZone: 0

    WlrLayershell.namespace: "quickshell:timer-overlay"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        bottom: true
        right: true
    }

    margins {
        bottom: 24
        right: 24
    }

    implicitWidth: 270
    implicitHeight: 82

    mask: Region {
        item: timerSurface
    }

    Item {
        id: cardWrapper
        anchors.fill: parent
        anchors.margins: 8

        property real yOffset: root.shouldShow ? 0 : 24
        opacity: root.shouldShow ? 1 : 0
        scale: root.shouldShow ? 1 : 0.88

        transform: Translate {
            y: cardWrapper.yOffset
        }

        Behavior on opacity {
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 280; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
        Behavior on yOffset {
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }

        // Elevation Drop Shadow
        RectangularShadow {
            anchors.fill: timerSurface
            radius: timerSurface.radius
            blur: 16
            spread: 1
            offset: Qt.vector2d(0, 6)
            color: Qt.alpha(Theme.shadow, 0.42)
            cached: true
        }

        // Glassy Card Surface
        Rectangle {
            id: timerSurface
            anchors.fill: parent
            radius: Variables.radiusPanel
            color: Qt.alpha(Theme.surfaceContainerHighest, 0.92)
            border.width: 1
            border.color: Qt.alpha(Theme.outlineVariant, 0.32)

            // Click anywhere to open Clock Section popup
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    PopupState.request("clock")
                }
            }

            // Main Content Row
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                anchors.topMargin: 8
                anchors.bottomMargin: 8
                spacing: 12

                // Rotating 12-sided Cookie Shape Badge
                Item {
                    Layout.preferredWidth: 38
                    Layout.preferredHeight: 38
                    Layout.alignment: Qt.AlignVCenter

                    MaterialShape {
                        id: cookieShape
                        anchors.fill: parent
                        shapeKey: "cookie12"
                        insetRatio: 0.05
                        fillColor: root.timerJustFinished
                            ? Theme.error
                            : (LunarTimerState.running
                                ? Theme.primary
                                : Qt.alpha(Theme.surfaceVariant, 0.8))

                        Behavior on fillColor {
                            ColorAnimation { duration: 250 }
                        }

                        RotationAnimation on rotation {
                            running: LunarTimerState.running
                            loops: Animation.Infinite
                            from: 0
                            to: 360
                            duration: 7500
                            easing.type: Easing.Linear
                        }
                    }

                    ShellIcon {
                        anchors.centerIn: parent
                        implicitSize: 18
                        iconName: root.timerJustFinished
                            ? "alarm-symbolic"
                            : (LunarTimerState.paused ? "media-playback-pause-symbolic" : "alarm-symbolic")
                        colorize: true
                        iconColor: root.timerJustFinished
                            ? Theme.errorForeground
                            : (LunarTimerState.running ? Theme.primaryForeground : Theme.surfaceVariantForeground)
                    }
                }

                // Countdown, Status & Mini Progress Bar
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 2

                    Text {
                        text: root.timeDisplay
                        color: root.timerJustFinished
                            ? Theme.error
                            : (LunarTimerState.running ? Theme.primaryContainerForeground : Theme.surfaceForeground)
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }

                    RowLayout {
                        spacing: 6

                        Text {
                            text: root.timerJustFinished
                                ? "Time is up!"
                                : (LunarTimerState.paused ? "Paused" : `${Math.round(root.progressElapsed * 100)}% elapsed`)
                            color: root.timerJustFinished ? Theme.error : Theme.surfaceForeground
                            opacity: 0.72
                            font.pixelSize: 10
                            font.weight: Font.Normal
                            renderType: Text.NativeRendering
                        }
                    }

                    // Integrated Sleek Progress Bar
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.maximumWidth: 100
                        height: 3
                        radius: 1.5
                        color: Qt.alpha(Theme.outlineVariant, 0.28)

                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            radius: parent.radius
                            width: parent.width * (root.timerJustFinished ? 1.0 : root.progressElapsed)
                            color: root.timerJustFinished
                                ? Theme.error
                                : (LunarTimerState.running ? Theme.primary : Theme.outline)

                            Behavior on width {
                                NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }

                // Action Controls
                RowLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4

                    // Play/Pause Button
                    Rectangle {
                        id: pauseBtn
                        implicitWidth: 30
                        implicitHeight: 30
                        radius: 15
                        color: pauseHover.hovered
                            ? Qt.alpha(Theme.primary, 0.20)
                            : Qt.alpha(Theme.surfaceContainerHigh, 0.40)

                        ShellIcon {
                            anchors.centerIn: parent
                            implicitSize: 15
                            iconName: LunarTimerState.running ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                            colorize: true
                            iconColor: pauseHover.hovered ? Theme.primary : Theme.surfaceForeground
                        }

                        HoverHandler { id: pauseHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                LunarTimerState.toggleStartPause()
                            }
                        }
                    }

                    // Reset / Stop Button
                    Rectangle {
                        id: resetBtn
                        implicitWidth: 30
                        implicitHeight: 30
                        radius: 15
                        color: resetHover.hovered
                            ? Qt.alpha(Theme.error, 0.20)
                            : Qt.alpha(Theme.surfaceContainerHigh, 0.40)

                        ShellIcon {
                            anchors.centerIn: parent
                            implicitSize: 14
                            iconName: "process-stop-symbolic"
                            colorize: true
                            iconColor: resetHover.hovered ? Theme.error : Theme.surfaceForeground
                        }

                        HoverHandler { id: resetHover }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                LunarTimerState.reset()
                            }
                        }
                    }
                }
            }
        }
    }
}
