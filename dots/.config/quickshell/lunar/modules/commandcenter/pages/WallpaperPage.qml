pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../theme"

Item {
    id: root

    readonly property var tileColors: [
        ["#e58b7e", "#3950a0"],
        ["#4036a4", "#151b5f"],
        ["#3b3d44", "#8e5636"],
        ["#101726", "#5c6585"],
        ["#0ab0db", "#07485f"],
        ["#c1d9f7", "#596db2"],
        ["#dce8eb", "#121b22"],
        ["#b3c9ff", "#415b9d"],
        ["#201a1a", "#d15d41"]
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 18

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: "Command Center"
                color: Theme.backgroundForeground
                font.pixelSize: 28
                font.bold: true
            }

            Text {
                text: "Wallpaper page scaffold with the floating Lunar command navbar."
                color: Theme.surfaceForeground
                opacity: 0.8
                font.pixelSize: 14
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            columnSpacing: 18
            rowSpacing: 18

            Repeater {
                model: 9

                delegate: Rectangle {
                    required property int index

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 156
                    radius: 18
                    color: Qt.alpha(Theme.surfaceRaised, 0.92)
                    border.width: 1
                    border.color: Qt.alpha(Theme.outlineSoft, 0.7)

                    Column {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        Rectangle {
                            width: parent.width
                            height: 116
                            radius: 14
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: root.tileColors[index][0] }
                                GradientStop { position: 1.0; color: root.tileColors[index][1] }
                            }
                        }

                        Text {
                            text: "wall-name.jpg"
                            color: Theme.backgroundForeground
                            opacity: 0.8
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
