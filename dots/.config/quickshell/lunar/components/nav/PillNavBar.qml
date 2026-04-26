pragma ComponentBehavior: Bound

import QtQuick

import "../../theme"
import "."

Item {
    id: root

    required property var items
    required property string currentItemId
    signal itemRequested(string itemId)

    implicitWidth: buttonRow.implicitWidth + 13
    implicitHeight: 54

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Theme.surfaceContainer, 0.92)
        border.width: 0.5
        border.color: Qt.alpha(Theme.outlineSoft, 0.16)
    }

    Row {
        id: buttonRow
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.items.length

            delegate: Item {
                required property int index
                readonly property var navItem: root.items[index] || ({ id: "", icon: "apps", label: "" })

                implicitWidth: button.implicitWidth
                implicitHeight: button.implicitHeight

                PillNavButton {
                    id: button
                    itemId: parent.navItem.id
                    iconName: parent.navItem.icon
                    labelText: parent.navItem.label
                    active: root.currentItemId === parent.navItem.id
                    onTriggered: root.itemRequested(itemId)
                }
            }
        }
    }
}
