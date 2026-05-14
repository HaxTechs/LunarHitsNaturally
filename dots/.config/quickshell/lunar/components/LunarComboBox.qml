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
    implicitHeight: 36

    spacing: 10
    padding: 0
    leftPadding: 12
    rightPadding: 36
    topPadding: 0
    bottomPadding: 0

    delegate: ItemDelegate {
        id: delegateRoot

        required property int index
        required property var modelData

        width: ListView.view ? ListView.view.width : 180
        height: 34
        padding: 0
        highlighted: root.highlightedIndex === index

        background: Rectangle {
            radius: 12
            color: delegateRoot.highlighted
                ? Qt.alpha(Theme.primaryContainer, 0.82)
                : delegateRoot.hovered
                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.7)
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
            color: delegateRoot.highlighted ? Theme.primaryContainerForeground : Theme.backgroundForeground
            font.pixelSize: 13
            font.weight: delegateRoot.highlighted ? Font.Medium : Font.Normal
            verticalAlignment: Text.AlignVCenter
            leftPadding: 12
            rightPadding: 12
            renderType: Text.NativeRendering
            elide: Text.ElideRight
        }
    }

    indicator: ShellIcon {
        x: root.width - width - 12
        y: (root.height - height) / 2
        implicitSize: 16
        iconName: root.arrowIconName
        iconColor: Qt.alpha(Theme.primaryFixedDim, root.enabled ? 0.96 : 0.42)
        rotation: root.popup.visible ? 180 : 0

        Behavior on rotation {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    contentItem: Text {
        leftPadding: 0
        rightPadding: 0
        text: root.displayText
        color: root.enabled ? Theme.backgroundForeground : Qt.alpha(Theme.backgroundForeground, 0.5)
        font.pixelSize: 13
        font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        elide: Text.ElideRight
    }

    background: Rectangle {
        id: fieldBackground

        radius: 14
        color: root.pressed
            ? Qt.alpha(Theme.secondaryContainer, 0.78)
            : Qt.alpha(Theme.secondaryContainer, 0.58)
        border.width: 1
        border.color: Qt.alpha(Theme.secondaryFixedDim, root.visualFocus ? 0.6 : 0.32)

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

    popup: Popup {
        id: popupRoot

        y: root.height + 6
        width: root.width
        padding: 0
        modal: false
        dim: false
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

        background: Item {
            implicitWidth: root.width
            implicitHeight: listView.implicitHeight + 12

            RectangularShadow {
                anchors.centerIn: popupFrame
                width: popupFrame.width
                height: popupFrame.height
                radius: popupFrame.radius
                blur: 18
                spread: 0
                offset: Qt.vector2d(0, 5)
                color: Qt.alpha(Theme.shadow, 0.26)
                cached: true
            }

            Rectangle {
                id: popupFrame

                anchors.fill: parent
                radius: 16
                color: Qt.alpha(Theme.surfaceContainer, 0.98)
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, 0.26)
            }
        }

        contentItem: ListView {
            id: listView

            clip: true
            implicitHeight: Math.min(contentHeight, 220)
            model: root.popup.visible ? root.delegateModel : null
            currentIndex: root.highlightedIndex
            spacing: 4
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
