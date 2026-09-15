pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../theme"
import "../../components"
import "../../components/nav"

Item {
    id: root
    required property var notifData
    
    implicitHeight: mainRect.implicitHeight

    Rectangle {
        id: mainRect
        width: parent.width
        implicitHeight: contentCol.implicitHeight + 24
        radius: Variables.radiusPanel
        color: Qt.alpha(Theme.surfaceContainerHigh, 0.42)
        border.color: Qt.alpha(Theme.outline, 0.2)
        border.width: 1

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onEntered: notifData.popupTimer.stop()
            onExited: notifData.popupTimer.start()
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

            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                // Left Column: Large Icon or Image
                Rectangle {
                    Layout.alignment: Qt.AlignTop
                    width: 48
                    height: 48
                    radius: Variables.radiusMd
                    color: Qt.alpha(Theme.primaryContainer, 0.5)
                    clip: true
                    
                    Loader {
                        anchors.fill: parent
                        sourceComponent: notifData.image !== "" ? imgComp : iconComp
                    }

                    Component {
                        id: imgComp
                        Image {
                            anchors.fill: parent
                            source: Qt.resolvedUrl(notifData.image)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }

                    Component {
                        id: iconComp
                        ShellIcon {
                            anchors.centerIn: parent
                            iconName: notifData.appIcon || "preferences-system-notifications-symbolic"
                            implicitSize: 12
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
                            text: notifData.timeStr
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
