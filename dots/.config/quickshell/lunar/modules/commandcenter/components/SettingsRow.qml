pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../theme"

RowLayout {
    id: root

    required property string label
    property string description: ""
    default property alias controls: controlSlot.data

    Layout.fillWidth: true
    spacing: Variables.spaceMd

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Text {
            text: root.label
            color: Theme.backgroundForeground
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            wrapMode: Text.Wrap
        }

        Text {
            visible: root.description.length > 0
            text: root.description
            color: Theme.surfaceForeground
            opacity: 0.72
            font.pixelSize: 11
            wrapMode: Text.Wrap
            renderType: Text.NativeRendering
        }
    }

    RowLayout {
        id: controlSlot
        spacing: Variables.spaceSm
    }
}
