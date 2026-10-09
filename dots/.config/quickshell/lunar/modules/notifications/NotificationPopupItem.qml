pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Qt5Compat.GraphicalEffects
import Quickshell

import "../../theme"
import "../../components"
import "../../components/nav"

Item {
    id: root
    required property var notifData
    
    property bool isTopCard: true
    property int stackIndex: 0
    property int stackCount: 1
    property bool isStackExpanded: false
    property real targetStackedHeight: 90
    property bool hasStackUnderneath: false

    implicitHeight: mainRect.implicitHeight
    height: implicitHeight

    Rectangle {
        id: mainRect

        readonly property real targetInset: (!root.isTopCard && !root.isStackExpanded)
            ? Math.min(root.stackIndex, 3) * 8
            : 0

        property real horizontalInset: targetInset

        Behavior on horizontalInset {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - (horizontalInset * 2)

        implicitHeight: (root.isTopCard || root.isStackExpanded)
            ? (contentCol.implicitHeight + 24)
            : root.targetStackedHeight
        height: implicitHeight
        radius: (!root.isTopCard && !root.isStackExpanded)
            ? Math.max(16, Variables.radiusPanel - (root.stackIndex * 2))
            : Variables.radiusPanel

        readonly property bool shouldBeOpaque: root.isTopCard && !root.isStackExpanded && root.hasStackUnderneath

        color: {
            if (root.isTopCard || root.isStackExpanded) {
                return shouldBeOpaque
                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.96)
                    : Qt.alpha(Theme.surfaceContainerHigh, 0.52);
            }
            if (root.stackIndex === 1) {
                return Qt.alpha(Theme.surfaceContainerHigh, 0.78);
            }
            return Qt.alpha(Theme.surfaceContainer, 0.85);
        }

        border.color: (!root.isTopCard && !root.isStackExpanded)
            ? "transparent"
            : Qt.alpha(Theme.outline, shouldBeOpaque ? 0.28 : 0.20)
        border.width: (!root.isTopCard && !root.isStackExpanded) ? 0 : 1

        Behavior on color {
            ColorAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }

        Behavior on implicitHeight {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: false
            enabled: root.isTopCard || root.isStackExpanded
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    notifData.close()
                } else {
                    notifData.invokeDefault()
                }
            }
        }

        ColumnLayout {
            id: contentCol
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            opacity: (root.isTopCard || root.isStackExpanded) ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on opacity {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                // Left Column: Fully Rounded Centered Icon or Image Container
                Item {
                    id: iconContainerWrapper
                    Layout.alignment: Qt.AlignVCenter
                    width: 54
                    height: 54

                    // Background circle
                    Rectangle {
                        id: iconBg
                        anchors.fill: parent
                        radius: width / 2
                        color: Qt.alpha(Theme.primaryContainer, 0.5)
                    }

                    // Mask for circular clipping of any image or boxy icon
                    Rectangle {
                        id: circleMask
                        anchors.fill: parent
                        radius: width / 2
                        visible: false
                    }

                    // Clipped content
                    Item {
                        id: iconContent
                        anchors.fill: parent
                        layer.enabled: true
                        layer.smooth: true
                        layer.effect: OpacityMask {
                            maskSource: circleMask
                        }

                        Image {
                            anchors.fill: parent
                            visible: !!(notifData && notifData.image)
                            source: (notifData && notifData.image) ? Qt.resolvedUrl(notifData.image) : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }

                        ShellIcon {
                            anchors.centerIn: parent
                            visible: !notifData || !notifData.image
                            width: 22
                            height: 22
                            iconName: (notifData && notifData.appIcon) || "notifications"
                            iconColor: Theme.primary
                            fill: 1.0
                        }
                    }
                }

                // Right Column: Header, Title, Body
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: 4

                    // App Name & Time
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        
                        Text {
                            Layout.fillWidth: true
                            text: (notifData && notifData.appName) || "Notification"
                            color: Theme.primary
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        Text {
                            text: (notifData && notifData.timeStr) ? notifData.timeStr : ""
                            color: Qt.alpha(Theme.backgroundForeground, 0.6)
                            font.pixelSize: 11
                        }
                    }

                    // Title / Summary
                    Text {
                        Layout.fillWidth: true
                        text: (notifData && notifData.summary) || ""
                        color: Theme.backgroundForeground
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        wrapMode: Text.Wrap
                    }

                    // Body
                    Text {
                        Layout.fillWidth: true
                        text: (notifData && notifData.body) || ""
                        color: Qt.alpha(Theme.backgroundForeground, 0.8)
                        font.pixelSize: 13
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                    }
                }
            }

            // Actions
            RowLayout {
                Layout.fillWidth: true
                visible: !!(notifData && notifData.actions && notifData.actions.length > 0)
                spacing: 8
                
                Repeater {
                    model: (notifData && notifData.actions) ? notifData.actions : []
                    delegate: Rectangle {
                        id: actionBtn
                        required property var modelData
                        Layout.fillWidth: true
                        height: 32

                        readonly property bool isDismiss: {
                            const id = (actionBtn.modelData.identifier || "").toLowerCase();
                            const txt = (actionBtn.modelData.text || "").toLowerCase();
                            return id.includes("dismiss") || id.includes("cancel") || id.includes("close")
                                || txt.includes("dismiss") || txt.includes("cancel") || txt.includes("close");
                        }

                        radius: btnMouse.containsMouse ? 8 : height / 2
                        scale: btnMouse.pressed ? 0.95 : (btnMouse.containsMouse ? 1.035 : 1.0)
                        color: isDismiss
                            ? (btnMouse.pressed
                                ? Qt.darker(Theme.surfaceContainerHighest, 1.2)
                                : (btnMouse.containsMouse ? Qt.alpha(Theme.errorContainer, 0.75) : Qt.alpha(Theme.tertiary, 0.65)))
                            : (btnMouse.pressed
                                ? Qt.darker(Theme.primary, 1.15)
                                : (btnMouse.containsMouse ? Theme.primary : Qt.alpha(Theme.primary, 0.85)))

                        Behavior on radius {
                            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                        }
                        Behavior on scale {
                            NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
                        }
                        Behavior on color {
                            ColorAnimation { duration: 180; easing.type: Easing.OutCubic }
                        }
                        
                        Text {
                            anchors.centerIn: parent
                            text: actionBtn.modelData.text
                            color: actionBtn.isDismiss
                                ? (btnMouse.containsMouse ? Theme.errorContainerForeground : Theme.backgroundForeground)
                                : Theme.primaryForeground
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        
                        MouseArea {
                            id: btnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                actionBtn.modelData.invoke()
                                notifData.close()
                            }
                        }
                    }
                }
            }
        }
    }
}
