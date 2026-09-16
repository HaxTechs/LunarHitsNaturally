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
    property bool isStackExpanded: false
    property real targetStackedHeight: 90

    implicitHeight: mainRect.implicitHeight
    height: implicitHeight

    RectangularShadow {
        anchors.fill: mainRect
        radius: mainRect.radius
        blur: 10
        spread: 0.5
        offset: Qt.vector2d(0, 4)
        color: Qt.alpha(Theme.shadow, 0.35)
        cached: true
        z: -1
    }

    Rectangle {
        id: mainRect
        width: parent.width
        implicitHeight: (root.isTopCard || root.isStackExpanded)
            ? (contentCol.implicitHeight + 24)
            : root.targetStackedHeight
        height: implicitHeight
        radius: Variables.radiusPanel
        color: Qt.alpha(Theme.surfaceContainerHigh, 0.55)
        border.color: Qt.alpha(Theme.outline, 0.24)
        border.width: 1

        Behavior on implicitHeight {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            enabled: root.isTopCard || root.isStackExpanded
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onEntered: if (notifData && notifData.pauseTimer) notifData.pauseTimer()
            onExited: if (notifData && notifData.resumeTimer) notifData.resumeTimer()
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
                            visible: notifData.image !== ""
                            source: notifData.image !== "" ? Qt.resolvedUrl(notifData.image) : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }

                        ShellIcon {
                            anchors.centerIn: parent
                            visible: notifData.image === ""
                            width: 22
                            height: 22
                            iconName: notifData.appIcon || "preferences-system-notifications-symbolic"
                            iconColor: Theme.primary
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
                            text: notifData.appName || "Notification"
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
                        text: notifData.summary
                        color: Theme.backgroundForeground
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        wrapMode: Text.Wrap
                    }

                    // Body
                    Text {
                        Layout.fillWidth: true
                        text: notifData.body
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
                visible: notifData.actions.length > 0
                spacing: 8
                
                Repeater {
                    model: notifData.actions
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
