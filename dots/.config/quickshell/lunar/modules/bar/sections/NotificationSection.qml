pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../../components/shapes"
import "../../.."
import "../../../theme"

DynamicShape {
    id: root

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

    expandedWidth: 320
    expandedHeight: 400
    expandedRadius: Variables.radiusPanel
    expandedContentMargins: Variables.spaceSm

    shapeColor: Qt.alpha(Theme.primaryContainer, 0.42)
    dropGap: Variables.spaceDshape

    onOpened: PopupState.open("notifications", root.anchorX, root.expandedHeight + root.dropGap)
    onClosed: if (PopupState.activeShape === "notifications") PopupState.close()

    Connections {
        target: PopupState
        function onActiveShapeChanged() {
            if (PopupState.activeShape !== "notifications")
                root.close()
        }
    }

    collapsedContent: Component {
        Item {
            id: collapsedRoot
            implicitWidth: contentRow.implicitWidth + (root.surfacePaddingX * 2)
            implicitHeight: contentRow.implicitHeight + (root.surfacePaddingY * 2)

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
                        iconName: root.hasNotifications ? "preferences-system-notifications-symbolic" : "preferences-system-notifications-symbolic"
                        iconColor: Theme.primaryForeground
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
            anchors.fill: parent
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
                        iconName: "edit-clear-all-symbolic"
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
                color: Qt.alpha(Theme.surfaceContainerHighest, 0.5)

                Text {
                    anchors.centerIn: parent
                    visible: !root.hasNotifications
                    text: "No new notifications"
                    color: Qt.alpha(Theme.backgroundForeground, 0.6)
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }

                ListView {
                    anchors.fill: parent
                    anchors.margins: Variables.spaceSm
                    visible: root.hasNotifications
                    clip: true
                    spacing: 8
                    model: root.appGroups

                    delegate: Item {
                        id: groupDelegate
                        required property var modelData
                        
                        width: ListView.view ? ListView.view.width : 0
                        implicitHeight: isExpanded ? expandedCol.implicitHeight : 64
                        
                        property bool isExpanded: false
                        
                        Behavior on implicitHeight {
                            NumberAnimation { duration: 250; easing.type: Easing.OutQuint }
                        }
                        
                        // Background stack effect when not expanded
                        Repeater {
                            model: isExpanded ? 0 : Math.min(modelData.notifications.length, 3)
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: index * 4
                                width: parent.width - (index * 8)
                                height: 64
                                radius: Variables.radiusMd
                                color: Qt.alpha(Theme.surfaceContainerHigh, 0.85 - (index * 0.2))
                                z: -index
                            }
                        }

                        Item {
                            anchors.fill: parent
                            visible: !isExpanded
                            
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 12
                                
                                Rectangle {
                                    width: 32
                                    height: 32
                                    radius: 8
                                    color: Qt.alpha(Theme.primaryContainer, 0.5)
                                    
                                    ShellIcon {
                                        anchors.centerIn: parent
                                        iconName: modelData.appIcon || "applications-system"
                                        implicitSize: 20
                                    }
                                }
                                
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.appName
                                        color: Theme.backgroundForeground
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        renderType: Text.NativeRendering
                                        elide: Text.ElideRight
                                    }
                                    
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.notifications.length + " notifications"
                                        color: Qt.alpha(Theme.backgroundForeground, 0.7)
                                        font.pixelSize: 11
                                        renderType: Text.NativeRendering
                                    }
                                }
                            }
                            
                            MouseArea {
                                anchors.fill: parent
                                onClicked: isExpanded = true
                            }
                        }
                        
                        ColumnLayout {
                            id: expandedCol
                            width: parent.width
                            visible: isExpanded
                            opacity: isExpanded ? 1 : 0
                            spacing: 8
                            
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.topMargin: 4
                                Layout.bottomMargin: 4
                                spacing: 8
                                
                                ShellIcon {
                                    iconName: modelData.appIcon || "applications-system"
                                    implicitSize: 16
                                }
                                
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.appName
                                    color: Theme.backgroundForeground
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                }
                                
                                Rectangle {
                                    width: 24
                                    height: 24
                                    radius: 12
                                    color: "transparent"
                                    
                                    ShellIcon {
                                        anchors.centerIn: parent
                                        iconName: "go-up-symbolic"
                                        implicitSize: 12
                                        iconColor: Theme.backgroundForeground
                                    }
                                    
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: isExpanded = false
                                    }
                                }
                            }
                            
                            Repeater {
                                model: modelData.notifications
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: notifCol.implicitHeight + 20
                                    radius: Variables.radiusMd
                                    color: Qt.alpha(Theme.surfaceContainerHigh, 0.85)
                                    
                                    ColumnLayout {
                                        id: notifCol
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 4
                                        
                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.summary
                                            color: Theme.backgroundForeground
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            renderType: Text.NativeRendering
                                            wrapMode: Text.Wrap
                                        }
                                        
                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.body
                                            color: Qt.alpha(Theme.backgroundForeground, 0.8)
                                            font.pixelSize: 12
                                            renderType: Text.NativeRendering
                                            wrapMode: Text.Wrap
                                            maximumLineCount: 4
                                            elide: Text.ElideRight
                                        }
                                    }
                                    
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            modelData.invokeDefault()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
