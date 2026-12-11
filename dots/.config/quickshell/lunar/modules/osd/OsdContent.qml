pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import "../../components"
import "../../core/state"
import "../../theme"

Item {
    id: root

    readonly property bool isLaunchMode: OsdState.mode === "launch"

    implicitWidth: isLaunchMode ? 320 : 270
    implicitHeight: 52

    Behavior on implicitWidth {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    // Glassy Card Surface
    Rectangle {
        id: pillSurface
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Theme.surfaceContainerHighest, 0.94)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.38)
        clip: true

        // ─── VIEW 1: Hardware Level Mode (Volume / Mic / Brightness / Lock) ──
        RowLayout {
            id: hardwareLayout
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 16
            spacing: 12
            visible: !root.isLaunchMode

            // Left Icon Badge
            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                Layout.alignment: Qt.AlignVCenter
                radius: 17

                readonly property color badgeColor: {
                    if (OsdState.isMuted) return Qt.alpha(Theme.errorContainer, 0.7)
                    if (OsdState.isBoosted) return Qt.alpha(Theme.secondaryContainer, 0.7)
                    if (OsdState.mode === "brightness") return Qt.alpha(Theme.tertiary, 0.20)
                    return Qt.alpha(Theme.primary, 0.18)
                }

                readonly property color iconColor: {
                    if (OsdState.isMuted) return Theme.error
                    if (OsdState.isBoosted) return Theme.secondary
                    if (OsdState.mode === "brightness") return Theme.tertiary
                    return Theme.primary
                }

                color: badgeColor
                Behavior on color { ColorAnimation { duration: 140 } }

                LunarIcon {
                    anchors.centerIn: parent
                    size: 19
                    icon: OsdState.icon
                    color: parent.iconColor
                    Behavior on color { ColorAnimation { duration: 140 } }
                }
            }

            // Middle Column: Title + Progress Track
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 4

                // Top Info Row
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: OsdState.title
                        color: Theme.surfaceForeground
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }

                    Text {
                        visible: OsdState.subtitle !== "" && OsdState.subtitle !== OsdState.title
                        text: `•  ${OsdState.subtitle}`
                        color: Qt.alpha(Theme.surfaceForeground, 0.55)
                        font.pixelSize: 10
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        Layout.maximumWidth: 100
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: OsdState.valueText
                        color: OsdState.isMuted
                            ? Theme.error
                            : (OsdState.isBoosted ? Theme.secondary : (OsdState.mode === "brightness" ? Theme.tertiary : Theme.primary))
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        font.family: Fonts.robotoFlexFamily
                        renderType: Text.NativeRendering
                    }
                }

                // Progress Bar Track
                Rectangle {
                    id: progressTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 6
                    radius: 3
                    color: Qt.alpha(Theme.surfaceVariant, 0.55)
                    clip: true

                    // Standard 0-100% Fill Bar
                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        radius: parent.radius
                        width: Math.min(progressTrack.width, progressTrack.width * Math.min(1.0, OsdState.value))
                        color: OsdState.isMuted
                            ? Theme.error
                            : (OsdState.mode === "brightness" ? Theme.tertiary : Theme.primary)

                        Behavior on width {
                            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                        }
                        Behavior on color {
                            ColorAnimation { duration: 130 }
                        }
                    }

                    // Over-amplification / Boost Fill Segment (for volume > 100%)
                    Rectangle {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        radius: parent.radius
                        visible: OsdState.isBoosted
                        width: progressTrack.width * Math.min(0.5, Math.max(0, OsdState.value - 1.0)) / 0.5
                        color: Theme.secondary

                        Behavior on width {
                            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
        }

        // ─── VIEW 2: App Launching Feedback Mode ─────────────────────────────
        RowLayout {
            id: launchLayout
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 14
            spacing: 12
            visible: root.isLaunchMode

            // Left App Icon Box
            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                Layout.alignment: Qt.AlignVCenter
                radius: 10
                color: Qt.alpha(Theme.primary, 0.16)
                border.width: 1
                border.color: Qt.alpha(Theme.primary, 0.32)

                IconImage {
                    id: launchAppIcon
                    anchors.centerIn: parent
                    implicitSize: 22
                    source: OsdState.appIcon || ""
                    visible: status === Image.Ready && source !== ""
                }

                LunarIcon {
                    anchors.centerIn: parent
                    size: 20
                    icon: "rocket_launch"
                    color: Theme.primary
                    visible: !launchAppIcon.visible
                }
            }

            // Middle Column: Launching Tag + App Name + Shimmer Track
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 3

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "LAUNCHING"
                        color: Theme.primary
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        font.family: Fonts.robotoFlexFamily
                        font.letterSpacing: 1.0
                        renderType: Text.NativeRendering
                    }

                    Item { Layout.fillWidth: true }
                }

                Text {
                    Layout.fillWidth: true
                    text: OsdState.appName
                    color: Theme.surfaceForeground
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    font.family: Fonts.robotoFlexFamily
                    renderType: Text.NativeRendering
                    elide: Text.ElideRight
                }

                // Shimmer Loader Track
                Rectangle {
                    id: shimmerTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 3
                    radius: 1.5
                    color: Qt.alpha(Theme.outlineVariant, 0.28)
                    clip: true

                    Rectangle {
                        id: shimmerRunner
                        width: 70
                        height: parent.height
                        radius: parent.radius
                        color: Theme.primary

                        SequentialAnimation on x {
                            running: root.isLaunchMode
                            loops: Animation.Infinite

                            NumberAnimation {
                                from: -70
                                to: shimmerTrack.width + 10
                                duration: 1100
                                easing.type: Easing.InOutQuad
                            }
                        }
                    }
                }
            }

            // Right Pulsing Dots Indicator
            Row {
                Layout.alignment: Qt.AlignVCenter
                spacing: 4

                Repeater {
                    model: 3
                    delegate: Rectangle {
                        id: pulseDot
                        required property int index

                        width: 5
                        height: 5
                        radius: 2.5
                        color: Theme.primary

                        SequentialAnimation on opacity {
                            running: root.isLaunchMode
                            loops: Animation.Infinite

                            PauseAnimation {
                                duration: pulseDot.index * 180
                            }
                            NumberAnimation {
                                to: 0.2
                                duration: 420
                                easing.type: Easing.InOutQuad
                            }
                            NumberAnimation {
                                to: 1.0
                                duration: 420
                                easing.type: Easing.InOutQuad
                            }
                            PauseAnimation {
                                duration: (2 - pulseDot.index) * 180
                            }
                        }
                    }
                }
            }
        }
    }
}
