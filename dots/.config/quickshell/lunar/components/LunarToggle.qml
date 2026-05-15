pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell

import "../core"
import "../theme"
import "nav"

Switch {
    id: root

    readonly property string offIconName: Quickshell.iconPath("close-symbolic", true) !== ""
        ? "close-symbolic"
        : "gtk-close-symbolic"

    implicitWidth: Math.max(implicitBackgroundWidth, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight + topPadding + bottomPadding)

    spacing: Variables.spaceMd
    padding: 0
    leftPadding: 0
    rightPadding: indicator.width + spacing

    indicator: Item {
        id: indicatorRoot

        x: root.mirrored ? 0 : root.width - width
        y: (root.height - height) / 2
        width: Variables.toggleWidth
        height: Variables.toggleHeight
        implicitWidth: width
        implicitHeight: height

        RectangularShadow {
            anchors.centerIn: track
            width: track.width
            height: track.height
            radius: track.radius
            blur: 14
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, root.checked ? 0.26 : 0.38)
            cached: true
        }

        Rectangle {
            id: track

            anchors.fill: parent
            radius: height / 2
            color: root.checked
                ? Qt.alpha(Theme.primaryFixed, root.enabled ? 1 : 0.7)
                : Qt.alpha(Theme.surfaceContainerHigh, root.enabled ? 0.72 : 0.34)
            border.width: root.checked ? 0 : 2
            border.color: root.checked
                ? Qt.alpha(Theme.primaryFixedForeground, 0.14)
                : Qt.alpha(Theme.outlineVariant, root.enabled ? 0.72 : 0.28)

            Behavior on color {
                ColorAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }
        }

        Rectangle {
            id: thumb

            width: Variables.toggleThumbSize
            height: Variables.toggleThumbSize
            radius: height / 2
            y: (indicatorRoot.height - height) / 2
            x: root.checked ? indicatorRoot.width - width - 4 : 4
            color: root.checked
                ? Qt.alpha(Theme.primaryForeground, root.enabled ? 1 : 0.76)
                : Qt.alpha(Theme.surfaceVariant, root.enabled ? 1 : 0.64)

            Behavior on x {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            ShellIcon {
                anchors.centerIn: parent
                visible: ConfigStore.options.ui.toggleIcons
                iconName: root.checked ? "check-symbolic" : root.offIconName
                iconColor: root.checked
                    ? Qt.alpha(Theme.primaryFixed, 0.98)
                    : Qt.alpha(Theme.surfaceVariantForeground, 0.96)
                implicitSize: 13

                Behavior on iconColor {
                    ColorAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    contentItem: Text {
        leftPadding: 0
        rightPadding: 0
        text: root.text
        color: root.enabled ? Theme.backgroundForeground : Qt.alpha(Theme.backgroundForeground, 0.5)
        opacity: enabled ? 1 : 0.72
        font.pixelSize: 13
        font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        elide: Text.ElideRight
    }
}
