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
    property real inactiveWidth: 32
    property real activeHorizontalPadding: 24
    property real buttonHeight: 42
    property real iconSize: 24
    property int labelPixelSize: 13

    implicitWidth: root.active ? activeRow.implicitWidth + root.activeHorizontalPadding : root.inactiveWidth
    implicitHeight: root.buttonHeight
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
            fill: root.active ? 1.0 : 0.0
            iconColor: root.active
                ? Theme.backgroundForeground
                : (navMouse.containsMouse ? Theme.backgroundForeground : Theme.navInactive)
            implicitSize: root.iconSize
            scale: root.active ? 1 : (navMouse.containsMouse ? 1.04 : 0.96)
            y: Math.round((parent.height - height) / 2)
            x: root.active
                ? root.sidePadding
                : Math.round((root.width - width) / 2)

            Behavior on fill {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on iconColor {
                ColorAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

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
            font.pixelSize: root.labelPixelSize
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
        id: navMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.triggered()
    }
}
