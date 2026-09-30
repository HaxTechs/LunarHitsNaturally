pragma ComponentBehavior: Bound

import QtQuick
import "../theme"
import "nav"

Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property color iconColor: root.textColor
    property string role: "normal" // "primary" | "destructive" | "cancel" | "normal"
    property real buttonHeight: 38
    property real radiusOverride: -1
    property bool loading: false
    property bool isDefault: false

    signal clicked()

    activeFocusOnTab: root.enabled && !root.loading
    implicitHeight: buttonHeight
    implicitWidth: Math.max(contentRow.implicitWidth + 32, 80)
    height: implicitHeight
    radius: (mouseArea.containsMouse || mouseArea.pressed) ? 8 : (radiusOverride >= 0 ? radiusOverride : (buttonHeight / 2))

    readonly property bool isPrimary: role === "primary"
    readonly property bool isDestructive: role === "destructive"
    readonly property bool isCancel: role === "cancel"

    readonly property color baseColor: {
        if (isPrimary) return Qt.alpha(Theme.primary, 0.85)
        if (isDestructive) return Theme.errorContainer
        if (isCancel) return Qt.alpha(Theme.surfaceContainerHighest, 0.75)
        return Qt.alpha(Theme.surfaceContainerHigh, 0.55)
    }

    readonly property color hoverColor: {
        if (isPrimary) return Theme.primary
        if (isDestructive) return Qt.tint(Theme.errorContainer, "#35ffffff")
        if (isCancel) return Qt.alpha(Theme.surfaceContainerHighest, 0.95)
        return Qt.alpha(Theme.surfaceContainerHighest, 0.8)
    }

    readonly property color pressColor: {
        if (isPrimary) return Qt.darker(Theme.primary, 1.15)
        if (isDestructive) return Qt.darker(Theme.errorContainer, 1.2)
        if (isCancel) return Qt.darker(Theme.surfaceContainerHighest, 1.2)
        return Qt.alpha(Theme.surfaceContainer, 0.9)
    }

    readonly property color textColor: {
        if (!root.enabled) return Qt.alpha(Theme.backgroundForeground, 0.38)
        if (isPrimary) return Theme.primaryForeground
        if (isDestructive) return Theme.errorContainerForeground
        return Theme.backgroundForeground
    }

    color: !root.enabled
        ? Qt.alpha(baseColor, 0.4)
        : (mouseArea.pressed ? pressColor : (mouseArea.containsMouse || root.activeFocus ? hoverColor : baseColor))

    border.width: root.activeFocus ? 2 : 0
    border.color: isDestructive ? Theme.error : Theme.primary

    scale: mouseArea.pressed ? 0.95 : (mouseArea.containsMouse ? 1.035 : 1.0)
    opacity: root.enabled ? 1.0 : 0.5

    Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 1.15 } }
    Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: root.enabled && !root.loading
        cursorShape: (root.enabled && !root.loading) ? Qt.PointingHandCursor : Qt.ArrowCursor
        acceptedButtons: Qt.LeftButton
        onClicked: {
            if (root.enabled && !root.loading) {
                root.clicked()
            }
        }
    }

    Keys.onPressed: event => {
        if (!root.enabled || root.loading) return
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.clicked()
            event.accepted = true
        }
    }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 8

        ShellIcon {
            id: btnIcon
            visible: root.icon !== "" && !root.loading
            iconName: root.icon
            iconColor: root.iconColor
            implicitSize: 16
            anchors.verticalCenter: parent.verticalCenter
        }

        // Loading spinner
        Item {
            visible: root.loading
            width: 16
            height: 16
            anchors.verticalCenter: parent.verticalCenter

            ShellIcon {
                anchors.centerIn: parent
                iconName: "process-working-symbolic"
                iconColor: root.iconColor
                implicitSize: 16
                RotationAnimation on rotation {
                    running: root.loading
                    loops: Animation.Infinite
                    from: 0
                    to: 360
                    duration: 900
                }
            }
        }

        Text {
            id: btnText
            text: root.text
            color: root.textColor
            font.pixelSize: 13
            font.weight: root.isPrimary || root.isDestructive ? Font.DemiBold : Font.Medium
            renderType: Text.NativeRendering
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
