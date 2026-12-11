pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../components"
import "../../theme"

Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property string variant: "number" // "number" | "operator" | "action" | "accent" | "error"
    property int fontSize: 18
    property bool isPressed: mouseArea.pressed

    signal clicked()

    Layout.fillWidth: true
    Layout.fillHeight: true
    radius: Variables.radiusMd

    // ─── Color Hierarchy ────────────────────────────────────────────────────────
    readonly property color baseColor: {
        switch (root.variant) {
            case "accent":   return Theme.primary
            case "operator": return Theme.secondaryContainer
            case "action":   return Qt.alpha(Theme.surfaceVariant, 0.7)
            case "error":    return Theme.errorContainer
            default:         return Qt.alpha(Theme.surfaceContainerHighest, 0.75) // number
        }
    }

    readonly property color hoverColor: {
        switch (root.variant) {
            case "accent":   return Qt.lighter(Theme.primary, 1.1)
            case "operator": return Qt.lighter(Theme.secondaryContainer, 1.12)
            case "action":   return Qt.alpha(Theme.surfaceVariant, 0.95)
            case "error":    return Qt.lighter(Theme.errorContainer, 1.1)
            default:         return Qt.alpha(Theme.surfaceContainerHighest, 0.95)
        }
    }

    readonly property color textColor: {
        switch (root.variant) {
            case "accent":   return Theme.primaryForeground
            case "operator": return Theme.secondaryContainerForeground
            case "action":   return Theme.surfaceVariantForeground
            case "error":    return Theme.errorContainerForeground
            default:         return Theme.surfaceForeground
        }
    }

    color: mouseArea.containsMouse ? root.hoverColor : root.baseColor
    border.width: 1
    border.color: mouseArea.containsMouse
        ? Qt.alpha(Theme.outlineVariant, 0.45)
        : Qt.alpha(Theme.outlineVariant, 0.22)

    scale: root.isPressed ? 0.93 : 1.0

    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on border.color { ColorAnimation { duration: 120 } }
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    // Icon or Text presentation
    Item {
        anchors.centerIn: parent
        implicitWidth: iconLoader.visible ? iconLoader.width : label.implicitWidth
        implicitHeight: iconLoader.visible ? iconLoader.height : label.implicitHeight

        LunarIcon {
            id: iconLoader
            anchors.centerIn: parent
            visible: root.icon !== ""
            size: 20
            icon: root.icon
            color: root.textColor
        }

        Text {
            id: label
            anchors.centerIn: parent
            visible: root.icon === ""
            text: root.text
            color: root.textColor
            font.pixelSize: root.fontSize
            font.weight: root.variant === "accent" ? Font.Bold : Font.DemiBold
            font.family: Fonts.robotoFlexFamily
            renderType: Text.NativeRendering
        }
    }
}
