pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell

import "../theme"
import "nav"

ComboBox {
    id: root

    readonly property int outerRadius: Variables.radiusControlOuter
    readonly property int innerRadius: popup.visible || pressed
        ? Variables.radiusControlInnerPressed
        : Variables.radiusControlInner
    readonly property int arrowSegmentWidth: Variables.comboArrowSegmentWidth
    readonly property int arrowSegmentOpenWidth: Variables.comboArrowSegmentOpenWidth
    readonly property int activeArrowSegmentWidth: popup.visible ? root.arrowSegmentOpenWidth : root.arrowSegmentWidth
    readonly property int segmentGap: Variables.controlSegmentGap
    readonly property string arrowIconName: Quickshell.iconPath("adw-expander-arrow-symbolic", true) !== ""
        ? "adw-expander-arrow-symbolic"
        : Quickshell.iconPath("arrow-symbolic", true) !== ""
            ? "arrow-symbolic"
            : "arrow"

    implicitWidth: Math.max(148, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Variables.controlHeightMd

    spacing: Variables.spaceSm
    padding: 0
    leftPadding: Variables.spaceMd
    rightPadding: root.arrowSegmentWidth + root.segmentGap + Variables.spaceMd - 2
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
            anchors.rightMargin: 0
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
        x: trailingSegment.x + (trailingSegment.width - width) / 2
        y: (root.height - height) / 2
        implicitSize: 13
        iconName: root.arrowIconName
        iconColor: root.enabled
            ? Qt.alpha(Theme.primaryContainerForeground, popup.visible ? 0.98 : 0.92)
            : Qt.alpha(Theme.primaryContainerForeground, 0.28)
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
        implicitWidth: root.implicitWidth
        implicitHeight: root.implicitHeight

        RectangularShadow {
            anchors.centerIn: leadingSegment
            width: leadingSegment.width
            height: leadingSegment.height
            radius: root.outerRadius
            blur: 12
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, root.pressed ? 0.12 : 0.22)
            cached: true
        }

        RectangularShadow {
            anchors.centerIn: trailingSegment
            width: trailingSegment.width
            height: trailingSegment.height
            radius: root.outerRadius
            blur: 12
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, popup.visible ? 0.18 : 0.24)
            cached: true
        }

        Rectangle {
            id: leadingSegment

            x: 0
            y: 0
            width: root.width - trailingSegment.width - root.segmentGap
            height: root.height
            topLeftRadius: root.outerRadius
            bottomLeftRadius: root.outerRadius
            topRightRadius: root.innerRadius
            bottomRightRadius: root.innerRadius
            color: root.pressed
                ? Qt.alpha(Theme.secondaryContainer, 0.86)
                : root.hovered
                    ? Qt.alpha(Theme.secondaryContainer, 0.72)
                    : Qt.alpha(Theme.secondaryContainer, 0.56)

            Behavior on color {
                ColorAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

        }

        Rectangle {
            anchors.fill: leadingSegment
            anchors.margins: 2
            topLeftRadius: Math.max(root.outerRadius - 2, 4)
            bottomLeftRadius: Math.max(root.outerRadius - 2, 4)
            topRightRadius: Math.max(root.innerRadius - 1, 2)
            bottomRightRadius: Math.max(root.innerRadius - 1, 2)
            color: Qt.alpha(Theme.surfaceContainerLow, 0.10)
        }

        Rectangle {
            id: trailingSegment

            x: root.width - width
            y: 0
            width: root.activeArrowSegmentWidth
            height: root.height
            topLeftRadius: popup.visible ? height / 2 : root.innerRadius
            bottomLeftRadius: popup.visible ? height / 2 : root.innerRadius
            topRightRadius: height / 2
            bottomRightRadius: height / 2
            color: popup.visible
                ? Qt.alpha(Theme.primary, 0.86)
                : root.hovered
                    ? Qt.alpha(Theme.primaryContainer, 0.90)
                    : Qt.alpha(Theme.primaryContainer, 0.78)

            Behavior on color {
                ColorAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            Behavior on width {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Behavior on x {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Behavior on topLeftRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Behavior on bottomLeftRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }

        Rectangle {
            anchors.fill: trailingSegment
            anchors.margins: 2
            topLeftRadius: popup.visible
                ? Math.max((trailingSegment.height / 2) - 2, 4)
                : Math.max(root.innerRadius - 1, 2)
            bottomLeftRadius: popup.visible
                ? Math.max((trailingSegment.height / 2) - 2, 4)
                : Math.max(root.innerRadius - 1, 2)
            topRightRadius: Math.max(root.outerRadius - 2, 4)
            bottomRightRadius: Math.max(root.outerRadius - 2, 4)
            color: Qt.alpha(Theme.primaryFixed, popup.visible ? 0.16 : 0.08)

            Behavior on topLeftRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Behavior on bottomLeftRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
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
