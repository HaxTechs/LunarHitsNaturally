pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects

import "../theme"

SpinBox {
    id: root

    readonly property int outerRadius: Variables.radiusControlOuter
    readonly property int innerRadius: root.activeFocus || root.up.pressed || root.down.pressed
        ? Variables.radiusControlInnerPressed
        : Variables.radiusControlInner
    readonly property int segmentGap: Variables.controlSegmentGap
    readonly property int buttonWidth: 38
    readonly property int fieldWidth: 74

    implicitWidth: buttonWidth * 2 + fieldWidth + segmentGap * 2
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
            anchors.centerIn: downSegment
            width: downSegment.width
            height: downSegment.height
            radius: root.outerRadius
            blur: 12
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, root.down.pressed ? 0.14 : 0.22)
            cached: true
        }

        Rectangle {
            id: downSegment

            anchors.fill: parent
            topLeftRadius: root.outerRadius
            bottomLeftRadius: root.outerRadius
            topRightRadius: root.innerRadius
            bottomRightRadius: root.innerRadius
            color: !root.enabled
                ? Qt.alpha(Theme.secondaryContainer, 0.36)
                : root.down.pressed
                    ? Qt.alpha(Theme.primary, 0.86)
                    : root.down.hovered
                        ? Qt.alpha(Theme.secondaryContainer, 0.78)
                        : Qt.alpha(Theme.secondaryContainer, 0.56)

            Behavior on color {
                ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
            }

            Behavior on topRightRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Behavior on bottomRightRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "\u2212"
            color: !root.enabled
                ? Qt.alpha(Theme.surfaceVariantForeground, 0.44)
                : root.down.pressed
                    ? Qt.alpha(Theme.primaryContainerForeground, 0.98)
                    : Qt.alpha(Theme.backgroundForeground, 0.78)
            font.pixelSize: 23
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
            anchors.centerIn: upSegment
            width: upSegment.width
            height: upSegment.height
            radius: root.outerRadius
            blur: 12
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, root.up.pressed ? 0.14 : 0.22)
            cached: true
        }

        Rectangle {
            id: upSegment

            anchors.fill: parent
            topLeftRadius: root.innerRadius
            bottomLeftRadius: root.innerRadius
            topRightRadius: root.outerRadius
            bottomRightRadius: root.outerRadius
            color: !root.enabled
                ? Qt.alpha(Theme.secondaryContainer, 0.36)
                : root.up.pressed
                    ? Qt.alpha(Theme.primary, 0.86)
                    : root.up.hovered
                        ? Qt.alpha(Theme.secondaryContainer, 0.78)
                        : Qt.alpha(Theme.secondaryContainer, 0.56)

            Behavior on color {
                ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
            }

            Behavior on topLeftRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Behavior on bottomLeftRadius {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "+"
            color: !root.enabled
                ? Qt.alpha(Theme.surfaceVariantForeground, 0.44)
                : root.up.pressed
                    ? Qt.alpha(Theme.primaryContainerForeground, 0.98)
                    : Qt.alpha(Theme.backgroundForeground, 0.78)
            font.pixelSize: 21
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
        anchors.leftMargin: root.buttonWidth + root.segmentGap
        anchors.right: parent.right
        anchors.rightMargin: root.buttonWidth + root.segmentGap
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
            radius: Variables.radiusSm
            blur: 12
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Theme.shadow, 0.18)
            cached: true
        }

        Rectangle {
            id: valueShell

            x: root.buttonWidth + root.segmentGap
            y: 0
            width: root.width - (root.buttonWidth * 2) - (root.segmentGap * 2)
            height: root.height
            radius: Variables.radiusSm
            color: root.activeFocus
                ? Qt.alpha(Theme.primarySoft, 0.30)
                : Qt.alpha(Theme.primarySoft, 0.18)
            border.width: 0
            border.color: "transparent"

            Behavior on color {
                ColorAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
        }

        Rectangle {
            anchors.fill: valueShell
            anchors.margins: 2
            radius: Math.max(Variables.radiusSm - 2, 4)
            color: Qt.alpha(Theme.surfaceContainerLow, root.activeFocus ? 0.06 : 0.03)
            border.width: 0
            border.color: "transparent"
        }

        Rectangle {
            anchors.fill: valueShell
            anchors.margins: 2
            radius: Math.max(Variables.radiusSm - 1, 4)
            color: Qt.alpha(Theme.primaryFixed, root.activeFocus ? 0.05 : 0.02)
            border.width: 0
            border.color: "transparent"
        }
    }
}
