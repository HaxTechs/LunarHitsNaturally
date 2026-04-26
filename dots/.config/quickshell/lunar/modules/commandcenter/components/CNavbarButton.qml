pragma ComponentBehavior: Bound

import QtQuick

import "../../../theme"

Item {
    id: root

    required property string pageId
    required property string iconText
    required property string labelText
    required property bool active
    signal triggered()

    implicitWidth: root.active ? activeRow.implicitWidth + 24 : 42
    implicitHeight: 42

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.active ? Qt.alpha(Theme.primarySoft, 0.5) : Qt.alpha(Theme.surfaceRaised, 0.18)
        border.width: root.active ? 1 : 0
        border.color: Qt.alpha(Theme.outlineSoft, 0.72)
    }

    Row {
        id: activeRow
        anchors.centerIn: parent
        spacing: root.active ? 8 : 0

        Text {
            text: root.iconText
            color: Theme.backgroundForeground
            font.pixelSize: 18
            renderType: Text.NativeRendering
        }

        Text {
            visible: root.active
            opacity: root.active ? 1 : 0
            text: root.labelText
            color: Theme.backgroundForeground
            font.pixelSize: 13
            font.bold: true
            renderType: Text.NativeRendering

            Behavior on opacity {
                NumberAnimation {
                    duration: 140
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.triggered()
    }
}
