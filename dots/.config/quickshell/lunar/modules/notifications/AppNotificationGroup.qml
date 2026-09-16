pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../theme"
import "../../components"
import "../../components/nav"
import "."

Item {
    id: root

    required property var modelData
    readonly property var groupData: modelData
    property bool isExpanded: false

    readonly property int notificationCount: groupData && groupData.notifications ? groupData.notifications.length : 0
    readonly property bool hasMultipleNotifications: notificationCount > 1
    visible: notificationCount > 0

    width: ListView.view ? ListView.view.width : (parent ? parent.width : 350)
    implicitWidth: width
    implicitHeight: contentCol.implicitHeight
    height: implicitHeight

    Column {
        id: contentCol
        width: parent.width
        spacing: 8

        // App Group Header
        Rectangle {
            id: headerRow
            width: parent.width - 96
            x: 36
            height: 38
            radius: height / 2
            color: headerMouse.containsMouse
                ? Qt.alpha(Theme.primary, 0.5)
                : Qt.alpha(Theme.primaryContainer, 0.68)

            Behavior on color {
                ColorAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10

                // App Icon in container
                Rectangle {
                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 26
                    radius: 7
                    color: Qt.alpha(Theme.primaryContainer, 0.5)

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: (root.groupData && root.groupData.appIcon) ? root.groupData.appIcon : "applications-system"
                        implicitSize: 16
                        iconColor: Theme.primary
                    }
                }

                // App Name
                Text {
                    Layout.fillWidth: true
                    text: (root.groupData && root.groupData.appName) ? root.groupData.appName : "Application"
                    color: Theme.backgroundForeground
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }

                // Count badge (if multiple)
                Rectangle {
                    visible: root.hasMultipleNotifications
                    Layout.preferredHeight: 20
                    Layout.preferredWidth: Math.max(20, countText.implicitWidth + 10)
                    Layout.alignment: Qt.AlignVCenter
                    radius: 10
                    color: Qt.alpha(Theme.surfaceContainerHighest, 0.75)

                    Text {
                        id: countText
                        anchors.centerIn: parent
                        text: root.notificationCount.toString()
                        color: Qt.alpha(Theme.backgroundForeground, 0.8)
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        renderType: Text.NativeRendering
                    }
                }

                // Chevron / Collapse Toggle Control
                Rectangle {
                    visible: root.hasMultipleNotifications
                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 26
                    radius: 13
                    color: headerMouse.containsMouse ? Qt.alpha(Theme.primaryContainer, 0.4) : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: root.isExpanded ? "go-up-symbolic" : "go-next-symbolic"
                        implicitSize: 14
                        iconColor: headerMouse.containsMouse ? Theme.primary : Theme.backgroundForeground
                    }
                }
            }

            // Click header to toggle expansion
            MouseArea {
                id: headerMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: root.hasMultipleNotifications ? Qt.PointingHandCursor : Qt.ArrowCursor
                acceptedButtons: Qt.LeftButton
                onClicked: {
                    if (root.hasMultipleNotifications) {
                        root.isExpanded = !root.isExpanded
                    }
                }
            }
        }

        // Real physical notification stack for this app
        NotificationStack {
            id: appStack
            width: parent.width
            model: root.groupData ? root.groupData.notifications : []
            enableHoverExpand: false
            animateEntrance: false
            expanded: root.isExpanded
            onRequestExpand: {
                if (root.hasMultipleNotifications) {
                    root.isExpanded = true
                }
            }
        }
    }
}
