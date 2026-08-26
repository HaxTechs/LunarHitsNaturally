pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell

import "../../theme"
import "../../components"
import "../../components/nav"

Item {
    id: root
    required property var notifData
    
    implicitHeight: mainRect.implicitHeight
    
    RectangularShadow {
        anchors.fill: mainRect
        radius: mainRect.radius
        blur: 16
        spread: 0
        offset: Qt.vector2d(0, 8)
        color: Qt.alpha(Theme.shadow, 0.4)
    }

    Rectangle {
        id: mainRect
        width: parent.width
        implicitHeight: contentCol.implicitHeight + 24
        radius: Variables.radiusLg
        color: Qt.alpha(Theme.surfaceContainerHigh, 0.85)
        border.color: Qt.alpha(Theme.outline, 0.2)
        border.width: 1

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: notifData.popupTimer.stop()
            onExited: notifData.popupTimer.start()
            onClicked: {
                notifData.invokeDefault()
            }
        }

        ColumnLayout {
            id: contentCol
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            // Header: App icon + App Name + Close button
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    width: 24
                    height: 24
                    radius: 6
                    color: Qt.alpha(Theme.primaryContainer, 0.4)
                    
                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: notifData.appIcon || "preferences-system-notifications-symbolic"
                        implicitSize: 14
                        iconColor: Theme.primary
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: notifData.appName || "Notification"
                    color: Theme.primary
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    renderType: Text.NativeRendering
                }

                Text {
                    text: notifData.timeStr
                    color: Qt.alpha(Theme.backgroundForeground, 0.6)
                    font.pixelSize: 11
                    renderType: Text.NativeRendering
                }

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
                    color: "transparent"

                    ShellIcon {
                        anchors.centerIn: parent
                        iconName: "window-close-symbolic"
                        implicitSize: 12
                        iconColor: Qt.alpha(Theme.backgroundForeground, 0.7)
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: parent.color = Qt.alpha(Theme.surfaceContainerHighest, 0.6)
                        onExited: parent.color = "transparent"
                        onClicked: notifData.close()
                    }
                }
            }

            // Body: Summary and Text
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // Optional Image
                Rectangle {
                    visible: notifData.image !== ""
                    width: visible ? 48 : 0
                    height: visible ? 48 : 0
                    radius: 8
                    color: Theme.surfaceContainerHighest
                    clip: true
                    
                    Image {
                        anchors.fill: parent
                        source: notifData.image !== "" ? Qt.resolvedUrl(notifData.image) : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        Layout.fillWidth: true
                        text: notifData.summary
                        color: Theme.backgroundForeground
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        renderType: Text.NativeRendering
                        wrapMode: Text.Wrap
                    }

                    Text {
                        Layout.fillWidth: true
                        text: notifData.body
                        color: Qt.alpha(Theme.backgroundForeground, 0.8)
                        font.pixelSize: 13
                        renderType: Text.NativeRendering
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
                        required property var modelData
                        Layout.fillWidth: true
                        height: 32
                        radius: 6
                        color: Qt.alpha(Theme.surfaceContainerHighest, 0.5)
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData.text
                            color: Theme.backgroundForeground
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            renderType: Text.NativeRendering
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: parent.color = Qt.alpha(Theme.surfaceContainerHighest, 0.8)
                            onExited: parent.color = Qt.alpha(Theme.surfaceContainerHighest, 0.5)
                            onClicked: {
                                modelData.invoke()
                                notifData.close()
                            }
                        }
                    }
                }
            }
        }
    }
}
