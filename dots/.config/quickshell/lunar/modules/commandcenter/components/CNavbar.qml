pragma ComponentBehavior: Bound

import QtQuick

import "../../../theme"
import "."

Item {
    id: root

    required property var pages
    required property string currentPage
    signal pageRequested(string pageId)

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
            model: root.pages.length

            delegate: CNavbarButton {
                readonly property var page: root.pages[index]
                pageId: page.id
                iconText: page.icon
                labelText: page.label
                active: root.currentPage === page.id
                onTriggered: root.pageRequested(pageId)
            }
        }
    }
}
