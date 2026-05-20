pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects

import "../theme"

SpinBox {
    id: root

    readonly property int buttonWidth: 38
    readonly property int fieldWidth: 72
    readonly property int innerGap: 6
    readonly property int fieldInset: 2

    implicitWidth: buttonWidth * 2 + fieldWidth + innerGap * 2
    implicitHeight: Variables.controlHeightMd

    editable: true
    spacing: 0
    padding: 0
    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0

    validator: IntValidator {
        bottom: Math.min(root.from, root.to)
        top: Math.max(root.from, root.to)
    }

    textFromValue: function(value, locale) {
        return Number(value).toLocaleString(locale, "f", 0)
    }

    valueFromText: function(text, locale) {
        return Number.fromLocaleString(locale, text)
    }

    down.indicator: Item {
        implicitWidth: root.buttonWidth
        implicitHeight: root.height
        x: 0
        y: 0

        RectangularShadow {
            anchors.centerIn: downButton
            width: downButton.width
            height: downButton.height
            radius: downButton.radius
            blur: 10
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, root.down.pressed ? 0.12 : 0.22)
            cached: true
        }

        Rectangle {
            id: downButton

            anchors.fill: parent
            radius: height / 2
            color: !root.enabled
                ? Qt.alpha(Theme.surfaceContainerHighest, 0.38)
                : root.down.pressed
                    ? Qt.alpha(Theme.primaryFixedDim, 0.96)
                    : root.down.hovered
                        ? Qt.alpha(Theme.primaryFixed, 0.96)
                        : Qt.alpha(Theme.primaryFixed, 0.88)

            Behavior on color {
                ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "\u2212"
            color: !root.enabled
                ? Qt.alpha(Theme.surfaceVariantForeground, 0.46)
                : Qt.alpha(Theme.surface, 0.66)
            font.pixelSize: 26
            font.weight: Font.DemiBold
            renderType: Text.NativeRendering
        }
    }

    up.indicator: Item {
        implicitWidth: root.buttonWidth
        implicitHeight: root.height
        x: root.width - width
        y: 0

        RectangularShadow {
            anchors.centerIn: upButton
            width: upButton.width
            height: upButton.height
            radius: upButton.radius
            blur: 10
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, root.up.pressed ? 0.12 : 0.22)
            cached: true
        }

        Rectangle {
            id: upButton

            anchors.fill: parent
            radius: height / 2
            color: !root.enabled
                ? Qt.alpha(Theme.surfaceContainerHighest, 0.38)
                : root.up.pressed
                    ? Qt.alpha(Theme.primaryFixedDim, 0.96)
                    : root.up.hovered
                        ? Qt.alpha(Theme.primaryFixed, 0.96)
                        : Qt.alpha(Theme.primaryFixed, 0.88)

            Behavior on color {
                ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "+"
            color: !root.enabled
                ? Qt.alpha(Theme.surfaceVariantForeground, 0.46)
                : Qt.alpha(Theme.surface, 0.66)
            font.pixelSize: 22
            font.weight: Font.DemiBold
            renderType: Text.NativeRendering
        }
    }

    contentItem: TextInput {
        z: 2
        text: root.displayText
        color: root.enabled
            ? Theme.backgroundForeground
            : Qt.alpha(Theme.backgroundForeground, 0.48)
        font.pixelSize: 17
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        selectByMouse: true
        readOnly: !root.editable
        validator: root.validator
        inputMethodHints: Qt.ImhFormattedNumbersOnly

        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: root.buttonWidth + root.innerGap
        anchors.right: parent.right
        anchors.rightMargin: root.buttonWidth + root.innerGap
        height: root.height

        onTextEdited: function() {
            root.value = root.valueFromText(text, root.locale)
        }
    }

    background: Item {
        implicitWidth: root.implicitWidth
        implicitHeight: root.implicitHeight

        RectangularShadow {
            anchors.centerIn: valueShell
            width: valueShell.width
            height: valueShell.height
            radius: valueShell.radius
            blur: 12
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, 0.16)
            cached: true
        }

        Rectangle {
            id: valueShell

            x: root.buttonWidth + root.innerGap
            y: 0
            width: root.width - (root.buttonWidth * 2) - (root.innerGap * 2)
            height: root.height
            radius: Variables.radiusSm
            color: Qt.alpha(Theme.surfaceContainerHighest, 0.30)
            border.width: 1
            border.color: Qt.alpha(Theme.outline, root.activeFocus ? 0.92 : 0.72)

            Behavior on border.color {
                ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
        }

        Rectangle {
            anchors.fill: valueShell
            anchors.margins: 3
            radius: Math.max(Variables.radiusSm - 2, 4)
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha(Theme.outlineVariant, 0.42)
        }

        Rectangle {
            anchors.fill: valueShell
            anchors.margins: root.fieldInset
            radius: Math.max(Variables.radiusSm - 1, 4)
            color: Qt.alpha(Theme.surfaceContainerLow, 0.14)
            border.width: 1
            border.color: Qt.alpha(Theme.backgroundForeground, 0.12)
        }
    }
}
