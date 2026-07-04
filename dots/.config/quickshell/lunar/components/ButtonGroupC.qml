pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../theme"
import "nav"

RowLayout {
    id: root

    property var model: []
    property int currentIndex: 0
    signal selected(int index, var modelData)

    spacing: Variables.controlSegmentGap

    Repeater {
        id: repeater
        model: root.model

        delegate: Rectangle {
            id: buttonRoot
            Layout.fillWidth: true
            Layout.preferredHeight: 36

            // Required properties under ComponentBehavior: Bound
            required property int index
            required property var modelData

            readonly property bool isSelected: root.currentIndex === index
            readonly property bool isFirst: index === 0
            readonly property bool isLast: index === (repeater.count - 1)

            // Shape-shifting corner radii calculation for M3:
            // - Selected items morph into a fully rounded pill (all 4 corners fully rounded)
            // - Outer boundary items retain outer rounding on their respective outer edges
            // - Unselected inner edges use standard inner radius for the connected look
            
            topLeftRadius: isSelected || isFirst
                ? height / 2
                : Variables.radiusControlInner

            bottomLeftRadius: isSelected || isFirst
                ? height / 2
                : Variables.radiusControlInner

            topRightRadius: isSelected || isLast
                ? height / 2
                : Variables.radiusControlInner

            bottomRightRadius: isSelected || isLast
                ? height / 2
                : Variables.radiusControlInner

            color: isSelected
                ? Theme.primaryContainer
                : mouseArea.hovered
                    ? Qt.alpha(Theme.surfaceContainerHighest, 0.9)
                    : Qt.alpha(Theme.surfaceContainerHighest, 0.75)

            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on topLeftRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on bottomLeftRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on topRightRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on bottomRightRadius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    root.currentIndex = index
                    root.selected(index, modelData)
                }
            }

            Row {
                anchors.centerIn: parent
                spacing: 6
                ShellIcon {
                    iconName: "check"
                    implicitSize: 12
                    iconColor: Theme.primaryContainerForeground
                    visible: buttonRoot.isSelected
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: typeof modelData === "string" ? modelData : (modelData.label || "")
                    color: buttonRoot.isSelected ? Theme.primaryContainerForeground : Theme.backgroundForeground
                    font.pixelSize: 12
                    font.weight: buttonRoot.isSelected ? Font.Medium : Font.Normal
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}
