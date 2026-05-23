pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import "../../../theme"

WrapperRectangle {
    id: root

    required property string label
    property string description: ""
    property string rowPosition: "single"
    property bool settingsRowItem: true
    default property alias controls: controlSlot.data

    readonly property bool hasDescription: root.description.length > 0
    readonly property real topRadius: {
        switch (root.rowPosition) {
        case "first":
            return Variables.settingsRowOuterRadius
        case "middle":
        case "last":
            return Variables.settingsRowInnerRadius
        default:
            return Variables.settingsRowOuterRadius
        }
    }
    readonly property real bottomRadius: {
        switch (root.rowPosition) {
        case "last":
            return Variables.settingsRowOuterRadius
        case "first":
        case "middle":
            return Variables.settingsRowInnerRadius
        default:
            return Variables.settingsRowOuterRadius
        }
    }

    function syncWithGroup() {
        let item = root.parent
        while (item) {
            if (typeof item.syncRowPositions === "function") {
                Qt.callLater(item.syncRowPositions)
                return
            }
            item = item.parent
        }
    }

    Layout.fillWidth: true
    implicitHeight: root.hasDescription
        ? Variables.settingsRowDescriptionMinHeight
        : Variables.settingsRowMinHeight

    margin: 0
    topLeftRadius: root.topRadius
    topRightRadius: root.topRadius
    bottomLeftRadius: root.bottomRadius
    bottomRightRadius: root.bottomRadius
    color: Qt.alpha(Theme.secondaryContainer, 0.34)
    Component.onCompleted: root.syncWithGroup()
    onVisibleChanged: root.syncWithGroup()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Variables.settingsRowPaddingX
        anchors.rightMargin: Variables.settingsRowPaddingX
        anchors.topMargin: Variables.settingsRowPaddingY
        anchors.bottomMargin: Variables.settingsRowPaddingY
        spacing: Variables.spaceMd

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.label
                color: Theme.backgroundForeground
                font.pixelSize: 13
                font.weight: Font.Medium
                elide: Text.ElideRight
                wrapMode: Text.NoWrap
                renderType: Text.NativeRendering
            }

            Text {
                Layout.fillWidth: true
                visible: root.hasDescription
                text: root.description
                color: Theme.surfaceForeground
                opacity: 0.72
                font.pixelSize: 11
                elide: Text.ElideRight
                wrapMode: Text.NoWrap
                renderType: Text.NativeRendering
            }
        }

        RowLayout {
            id: controlSlot
            spacing: Variables.spaceSm
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
