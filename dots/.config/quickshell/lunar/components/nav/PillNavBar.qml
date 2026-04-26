pragma ComponentBehavior: Bound

import QtQuick

import "../../theme"
import "."

Item {
    id: root

    required property var items
    required property string currentItemId
    signal itemRequested(string itemId)

    implicitWidth: buttonRow.implicitWidth + 18
    implicitHeight: 54

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Theme.surface, 0.92)
        border.width: 1
        border.color: Qt.alpha(Theme.outlineSoft, 0.9)
    }

    Row {
        id: buttonRow
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.items

            delegate: PillNavButton {
                itemId: modelData.id
                iconText: modelData.icon
                labelText: modelData.label
                active: root.currentItemId === modelData.id
                onTriggered: root.itemRequested(itemId)
            }
        }
    }
}
