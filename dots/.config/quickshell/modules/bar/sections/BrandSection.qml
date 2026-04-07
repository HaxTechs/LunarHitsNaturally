pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../theme"

Item {
    id: root

    required property string screenName

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    RowLayout {
        id: layout
        anchors.fill: parent
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 10
            Layout.preferredHeight: 10
            radius: 5
            color: Theme.primary
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            Text {
                text: "Lunar"
                color: Theme.backgroundForeground
                font.pixelSize: 15
                font.bold: true
            }

            Text {
                text: root.screenName
                color: Theme.surfaceForeground
                opacity: 0.72
                font.pixelSize: 11
            }
        }
    }
}
