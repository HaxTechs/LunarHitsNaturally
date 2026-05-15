pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell

import "../theme"
import "nav"

ComboBox {
    id: root

    readonly property string arrowIconName: Quickshell.iconPath("adw-expander-arrow-symbolic", true) !== ""
        ? "adw-expander-arrow-symbolic"
        : Quickshell.iconPath("arrow-symbolic", true) !== ""
            ? "arrow-symbolic"
            : "arrow"

    implicitWidth: Math.max(144, implicitContentWidth + leftPadding + rightPadding + indicator.width)
    implicitHeight: Variables.controlHeightMd

    spacing: Variables.spaceSm
    padding: 0
    leftPadding: Variables.spaceMd
    rightPadding: 32
    topPadding: 0
    bottomPadding: 0

    delegate: ItemDelegate {
        id: delegateRoot

        required property int index
        required property var modelData

        width: ListView.view ? ListView.view.width : 180
        height: Variables.controlHeightMd - 2
        padding: 0
        highlighted: root.highlightedIndex === index

        background: Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 0
            anchors.rightMargin: 15
            radius: Variables.radiusSm
            color: delegateRoot.highlighted
                ? Qt.alpha(Theme.primaryContainer, 0.82)
                : delegateRoot.hovered
                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.5)
                    : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }
            }
        }

        contentItem: Text {
            text: root.textRole ? delegateRoot.modelData[root.textRole] : delegateRoot.modelData
            color: delegateRoot.highlighted
                ? Theme.primaryContainerForeground
                : Qt.alpha(Theme.backgroundForeground, 0.88)
            font.pixelSize: 13
            font.weight: delegateRoot.highlighted ? Font.Medium : Font.Normal
            verticalAlignment: Text.AlignVCenter
            leftPadding: Variables.spaceMd
            rightPadding: Variables.spaceMd
            renderType: Text.NativeRendering
            elide: Text.ElideRight

            Behavior on color {
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }
        }
    }

    indicator: ShellIcon {
        x: root.width - width - 11
        y: (root.height - height) / 2
        implicitSize: 13
        iconName: root.arrowIconName
        iconColor: Qt.alpha(Theme.primaryFixedDim, root.enabled ? 0.48 : 0.22)
        rotation: root.popup.visible ? 90 : 0

        Behavior on rotation {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Behavior on iconColor {
            ColorAnimation { duration: 160; easing.type: Easing.OutCubic }
        }
    }

    contentItem: Text {
        leftPadding: 0
        rightPadding: 0
        text: root.displayText
        color: root.enabled
            ? Theme.backgroundForeground
            : Qt.alpha(Theme.backgroundForeground, 0.45)
        font.pixelSize: 13
        font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        elide: Text.ElideRight
    }

    background: Item {
        RectangularShadow {
            anchors.centerIn: fieldBackground
            width: fieldBackground.width
            height: fieldBackground.height
            radius: fieldBackground.radius
            blur: 10
            spread: 0
            offset: Qt.vector2d(0, 3)
            color: Qt.alpha(Theme.shadow, root.pressed ? 0.10 : 0.18)
            cached: true

            Behavior on color {
                ColorAnimation { duration: 160; easing.type: Easing.OutCubic }
            }
        }

        Rectangle {
            id: fieldBackground

            anchors.fill: parent
            radius: Variables.radiusMd
            color: root.pressed
                ? Qt.alpha(Theme.secondaryContainer, 0.82)
                : root.hovered
                    ? Qt.alpha(Theme.secondaryContainer, 0.68)
                    : Qt.alpha(Theme.secondaryContainer, 0.52)
            border.width: root.pressed ? 0 : 0
            border.color: Qt.alpha(Theme.outlineSoft, root.visualFocus ? 0.55 : root.hovered ? 0.22 : 0.12)

            Behavior on color {
                ColorAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on border.color {
                ColorAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    popup: Popup {
        id: popupRoot

        y: root.height + 6
        width: root.width
        padding: 0
        modal: false
        dim: false
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

        enter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 160; easing.type: Easing.OutCubic }
                NumberAnimation { property: "y"; from: root.height + 2; to: root.height + 6; duration: 160; easing.type: Easing.OutCubic }
            }
        }

        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 120; easing.type: Easing.InCubic }
        }

        background: Item {
            implicitWidth: root.width
            implicitHeight: listView.implicitHeight + 12

            RectangularShadow {
                anchors.centerIn: popupFrame
                width: popupFrame.width
                height: popupFrame.height
                radius: popupFrame.radius
                blur: 22
                spread: 0
                offset: Qt.vector2d(0, 6)
                color: Qt.alpha(Theme.shadow, 0.28)
                cached: true
            }

            Rectangle {
                id: popupFrame

                anchors.fill: parent
                radius: Variables.radiusXl
                color: Qt.alpha(Theme.surfaceContainer, 0.98)
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, 0.22)
            }
        }

        contentItem: Item {
            implicitHeight: Math.min(listView.contentHeight, 220)

            ListView {
                id: listView

                anchors.fill: parent
                clip: true
                implicitHeight: Math.min(contentHeight, 220)
                model: root.popup.visible ? root.delegateModel : null
                currentIndex: root.highlightedIndex
                spacing: 0
                boundsBehavior: Flickable.StopAtBounds
                leftMargin: 6
                rightMargin: 6
                topMargin: 6
                bottomMargin: 6
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
            }
        }
    }
}
