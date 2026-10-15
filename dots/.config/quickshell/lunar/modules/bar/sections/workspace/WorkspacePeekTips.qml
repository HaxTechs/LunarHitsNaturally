pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell

import "../../../../components"
import "../../../../theme"

Item {
    id: root

    property bool isOpen: false
    property string positionMode: "outside-right"
    readonly property bool popupHovered: tipsPopupHover.hovered

    readonly property var tipRows: [
        { keyLabel: "Click / Enter", actionLabel: "Switch to app" },
        { keyLabel: "Right-Click / Space", actionLabel: "Pull to workspace" },
        { keyLabel: "Tab / Arrows", actionLabel: "Select app" },
        { keyLabel: "Esc", actionLabel: "Close peek" }
    ]

    width: 222
    height: tipsCol.implicitHeight + 16
    visible: opacity > 0.01
    opacity: root.isOpen ? 1.0 : 0.0
    scale: root.isOpen ? 1.0 : 0.94
    transformOrigin: root.positionMode === "outside-right" ? Item.TopLeft : Item.TopRight

    Behavior on opacity {
        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
    }
    Behavior on scale {
        NumberAnimation { duration: 170; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
    }

    HoverHandler {
        id: tipsPopupHover
    }

    RectangularShadow {
        anchors.fill: tipsSurface
        radius: tipsSurface.radius
        blur: 14
        spread: 0
        offset: Qt.vector2d(0, 5)
        color: Qt.alpha(Theme.shadow, 0.42)
        cached: true
    }

    Rectangle {
        id: tipsSurface
        anchors.fill: parent
        radius: 16
        color: Qt.alpha(Qt.darker(Theme.secondaryContainer, 1.45), 0.94)
    }

    ColumnLayout {
        id: tipsCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        spacing: 2

        Repeater {
            model: root.tipRows

            delegate: Rectangle {
                id: tipRow
                required property var modelData
                required property int index

                readonly property bool isFirstTip: index === 0
                readonly property bool isLastTip: index === (root.tipRows.length - 1)

                Layout.fillWidth: true
                Layout.preferredHeight: 24
                topLeftRadius: isFirstTip ? 11 : 4
                topRightRadius: isFirstTip ? 11 : 4
                bottomLeftRadius: isLastTip ? 11 : 4
                bottomRightRadius: isLastTip ? 11 : 4
                color: Qt.alpha(Theme.primaryContainer, 0.56)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 6

                    Rectangle {
                        Layout.preferredHeight: 16
                        Layout.preferredWidth: keyText.implicitWidth + 10
                        radius: 5
                        color: Qt.alpha(Theme.primary, 0.88)

                        Text {
                            id: keyText
                            anchors.centerIn: parent
                            text: tipRow.modelData.keyLabel
                            color: Theme.primaryForeground
                            font.pixelSize: 9
                            font.weight: Font.ExtraBold
                            renderType: Text.NativeRendering
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: tipRow.modelData.actionLabel
                        color: Theme.backgroundForeground
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
}
