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

    ColumnLayout {
        anchors.fill: parent
        spacing: Variables.radiusXxl

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: root.pageTitle
                color: Theme.backgroundForeground
                font.pixelSize: 28
                font.bold: true
            }

            Text {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: root.searchQuery
                    ? `Search placeholder for "${root.searchQuery}" in ${root.pageTitle}.`
                    : root.pageSubtitle
                color: Theme.surfaceForeground
                opacity: 0.78
                font.pixelSize: 14
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Variables.radiusPanelLarge
            color: Qt.alpha(root.accentColor, 0.14)
            border.width: 1
            border.color: Qt.alpha(Theme.outlineSoft, 0.62)

            Text {
                anchors.centerIn: parent
                text: `${root.pageTitle} page scaffold`
                color: Theme.backgroundForeground
                opacity: 0.72
                font.pixelSize: 18
            }
        }
    }
}
