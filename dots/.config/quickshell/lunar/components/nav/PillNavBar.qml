pragma ComponentBehavior: Bound

import QtQuick

import "../../theme"
import "."

Item {
    id: root

    required property var items
    required property string currentItemId
    signal itemRequested(string itemId)

    property var activeDelegate: null
    property real backgroundHorizontalPadding: 6.5
    property real backgroundVerticalPadding: 6
    property real itemSpacing: 8
    property real buttonHeight: 42
    property real inactiveButtonWidth: 32
    property real activeHorizontalPadding: 24
    property real buttonSidePadding: 12
    property real buttonIconGap: 8
    property real iconSize: 24
    property int labelPixelSize: 13

    implicitWidth: buttonRow.implicitWidth + (root.backgroundHorizontalPadding * 2)
    implicitHeight: root.buttonHeight + (root.backgroundVerticalPadding * 2)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Theme.surfaceContainer, 0.92)
        border.width: 0.5
        border.color: Qt.alpha(Theme.outlineSoft, 0.16)
    }

    Rectangle {
        id: activeIndicator
        x: buttonRow.x + (root.activeDelegate ? root.activeDelegate.x : 0)
        y: buttonRow.y + (root.activeDelegate ? root.activeDelegate.y : 0)
        width: root.activeDelegate ? root.activeDelegate.width : 32
        height: root.activeDelegate ? root.activeDelegate.height : 42
        radius: height / 2
        color: Qt.alpha(Theme.primarySoft, 0.5)
        visible: root.activeDelegate !== null

        Behavior on x {
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutCubic
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    Row {
        id: buttonRow
        anchors.centerIn: parent
        spacing: root.itemSpacing

        Repeater {
            model: root.items.length

            delegate: Item {
                id: delegateRoot
                required property int index
                readonly property var navItem: root.items[index] || ({ id: "", icon: "apps", label: "" })

                implicitWidth: button.implicitWidth
                implicitHeight: button.implicitHeight

                onXChanged: {
                    if (button.active)
                        root.activeDelegate = delegateRoot
                }

                onWidthChanged: {
                    if (button.active)
                        root.activeDelegate = delegateRoot
                }

                PillNavButton {
                    id: button
                    itemId: parent.navItem.id
                    iconName: parent.navItem.icon
                    labelText: parent.navItem.label
                    active: root.currentItemId === parent.navItem.id
                    buttonHeight: root.buttonHeight
                    inactiveWidth: root.inactiveButtonWidth
                    activeHorizontalPadding: root.activeHorizontalPadding
                    sidePadding: root.buttonSidePadding
                    iconGap: root.buttonIconGap
                    iconSize: root.iconSize
                    labelPixelSize: root.labelPixelSize
                    onActiveChanged: {
                        if (active)
                            root.activeDelegate = delegateRoot
                    }
                    onTriggered: root.itemRequested(itemId)
                }

                Component.onCompleted: {
                    if (button.active)
                        root.activeDelegate = delegateRoot
                }
            }
        }
    }
}
