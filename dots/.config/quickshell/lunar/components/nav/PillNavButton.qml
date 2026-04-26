pragma ComponentBehavior: Bound

import QtQuick

import "../../theme"

Item {
    id: root

    required property string itemId
    required property string iconName
    required property string labelText
    required property bool active
    signal triggered()

    property real sidePadding: 12
    property real iconGap: 8

    implicitWidth: root.active ? activeRow.implicitWidth + 24 : 32
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Item {
        id: activeRow
        anchors.fill: parent
        implicitWidth: iconItem.implicitWidth + (root.active ? root.iconGap + label.implicitWidth : 0)
        implicitHeight: Math.max(iconItem.implicitHeight, label.implicitHeight)

        ShellIcon {
            id: iconItem
            iconName: root.iconName
            iconColor:  root.active ? 'white' : Theme.navInactive
            implicitSize: 24
            scale: root.active ? 1 : 0.96
            y: Math.round((parent.height - height) / 2)
            x: root.active
                ? root.sidePadding
                : Math.round((root.width - width) / 2)

            Behavior on scale {
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on x {
                NumberAnimation {
                    duration: 210
                    easing.type: Easing.OutCubic
                }
            }
        }

        Text {
            id: label
            x: iconItem.x + iconItem.width + root.iconGap
            y: Math.round((parent.height - height) / 2)
            opacity: root.active ? 1 : 0
            text: root.labelText
            color: Theme.backgroundForeground
            font.pixelSize: 13
            font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            height: Math.ceil(contentHeight)
            visible: opacity > 0

            Behavior on x {
                NumberAnimation {
                    duration: 210
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 170
                    easing.type: Easing.OutCubic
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
