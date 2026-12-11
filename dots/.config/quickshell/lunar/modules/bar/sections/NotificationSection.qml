pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

import "../../../components"
import "../../../components/nav"
import "../../../components/shapes"
import "../../notifications"
import "../../.."
import "../../../theme"

DynamicShape {
    id: root

    property var screenModel: null
    readonly property var hyprMonitor: screenModel ? Hyprland.monitorFor(screenModel) : null
    readonly property bool isFocusedMonitor: (hyprMonitor && Hyprland.focusedMonitor)
        ? (hyprMonitor.id === Hyprland.focusedMonitor.id)
        : (screenModel === Quickshell.screens[0])

    property var notClosed: NotificationState.notClosed
    readonly property bool hasNotifications: notClosed.length > 0
    property var appGroups: NotificationState.appGroups

    readonly property int surfacePaddingX: 6
    readonly property int surfacePaddingY: 3
    readonly property int surfaceRadius: Variables.radiusXl

    horizontalAnchor: "right"
    verticalAnchor: "top"
    anchorY: root.parent ? (root.parent.height - root.collapsedHeight) / 2 : 0

    collapsedWidth: root.collapsedItem ? root.collapsedItem.implicitWidth : 70
    collapsedHeight: root.collapsedItem ? root.collapsedItem.implicitHeight : 26
    collapsedRadius: root.surfaceRadius
    collapsedContentMargins: 0

    expandedWidth: 398
    expandedHeight: 480
    expandedRadius: Variables.radiusPanelLarge
    expandedContentMargins: Variables.spaceLg

    shapeColor: Qt.alpha(Theme.primaryContainer, 0.42)
    dropGap: Variables.spaceDshape
    animationDuration: 460
    openEasing: Easing.OutBack
    bounceOvershoot: 1.16

    onOpened: PopupState.open("notifications", root.anchorX, root.expandedHeight + root.dropGap)
    onClosed: {
        if (PopupState.activeShape === "notifications")
            PopupState.close()
    }

    Connections {
        target: PopupState
        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "notifications")
                root.close()
        }
        function onShapeRequested(shape) {
            if (shape === "notifications" && root.isFocusedMonitor) {
                root.toggle()
            }
        }
    }

    collapsedContent: Component {
        Item {
            id: collapsedRoot
            implicitWidth: contentRow.implicitWidth + (root.surfacePaddingX * 2)
            implicitHeight: contentRow.implicitHeight + (root.surfacePaddingY * 2)

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggle()
            }

            RectangularShadow {
                anchors.fill: surface
                radius: surface.radius
                blur: 5
                spread: 1
                offset: Qt.vector2d(0, 4)
                color: Qt.alpha(Theme.shadow, 0.28)
                cached: true
            }

            Rectangle {
                id: surface
                anchors.fill: parent
                radius: root.surfaceRadius
                color: Qt.alpha(Theme.primaryContainer, 0.42)
            }

            RowLayout {
                id: contentRow
                anchors.fill: parent
                anchors.leftMargin: root.surfacePaddingX
                anchors.rightMargin: root.surfacePaddingX
                anchors.topMargin: root.surfacePaddingY
                anchors.bottomMargin: root.surfacePaddingY
                spacing: 6

                MaterialShape {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                    shapeKey: "circle"
                    fillColor: Qt.alpha(Theme.primary, 0.85)
                    insetRatio: 0

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: root.hasNotifications ? "notifications_active" : "notifications"
                        iconColor: Theme.primaryForeground
                        fill: 1.0
                        implicitSize: 12
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignVCenter
                    text: root.hasNotifications ? root.notClosed.length.toString() : "0"
                    color: Theme.backgroundForeground
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    content: Component {
        ColumnLayout {
            width: root.expandedWidth - (root.expandedContentMargins * 2)
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Variables.spaceSm

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 32

                Text {
                    Layout.fillWidth: true
                    text: "Notification Center"
                    color: Theme.backgroundForeground
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                }

                Rectangle {
                    width: 32
                    height: 24
                    radius: height / 2
                    visible: root.hasNotifications
                    color: Qt.alpha(Theme.surfaceContainerHighest, 0.5)

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: "clear_all"
                        iconColor: Theme.backgroundForeground
                        implicitSize: 14
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            NotificationState.clearAll()
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Variables.radiusMd
                color: Qt.alpha(Theme.surfaceContainerHighest, 0.25)
                clip: true

                Text {
                    anchors.centerIn: parent
                    visible: !root.hasNotifications
                    text: "No new notifications"
                    color: Qt.alpha(Theme.backgroundForeground, 0.6)
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }

                ListView {
                    id: notifListView
                    anchors.fill: parent
                    anchors.margins: Variables.spaceSm
                    visible: root.hasNotifications
                    clip: true
                    spacing: 12
                    model: root.appGroups
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: AppNotificationGroup {
                        width: ListView.view ? ListView.view.width : parent.width
                    }
                }
            }
        }
    }
}
