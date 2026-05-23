pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../theme"

Item {
    id: root

    required property string pageTitle
    required property string pageSubtitle
    property color accentColor: Theme.primarySoft
    property string searchQuery: ""

    Text {
        anchors.centerIn: parent
        text: root.pageTitle
        color: Qt.alpha(root.accentColor, 0.92)
        font.pixelSize: 42
        font.weight: Font.DemiBold
        style: Text.Outline
        styleColor: Qt.alpha(root.accentColor, 0.08)
        renderType: Text.NativeRendering
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: 34
        text: root.searchQuery
            ? `Filtering ${root.pageTitle.toLowerCase()} for "${root.searchQuery}".`
            : ""
        visible: text.length > 0
        color: Theme.surfaceForeground
        opacity: 0.72
        font.pixelSize: 12
        renderType: Text.NativeRendering
    }
}
