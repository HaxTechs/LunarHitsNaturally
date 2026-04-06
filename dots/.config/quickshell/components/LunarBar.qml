import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

import "../services"

Scope {
    id: root
    property string timeText: Qt.formatDateTime(new Date(), "ddd dd MMM  hh:mm")

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel
            required property var modelData

            screen: modelData
            color: "transparent"
            implicitHeight: 54

            anchors {
                top: true
                left: true
                right: true
            }

            WlrLayershell.namespace: "quickshell:bar"

            Rectangle {
                anchors {
                    fill: parent
                    leftMargin: 14
                    rightMargin: 14
                    topMargin: 10
                    bottomMargin: 6
                }

                radius: 22
                color: Theme.surface
                opacity: 0.92
                border.color: Theme.outline
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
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
                        spacing: 0

                        Text {
                            text: "Lunar"
                            color: Theme.backgroundForeground
                            font.pixelSize: 15
                            font.bold: true
                        }

                        Text {
                            text: panel.screen.name
                            color: Theme.surfaceForeground
                            opacity: 0.72
                            font.pixelSize: 11
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignVCenter
                        radius: 16
                        color: Theme.background
                        opacity: 0.82
                        border.color: Theme.outline
                        border.width: 1
                        implicitHeight: 32
                        implicitWidth: clockLabel.implicitWidth + 24

                        Text {
                            id: clockLabel
                            anchors.centerIn: parent
                            text: root.timeText
                            color: Theme.backgroundForeground
                            font.pixelSize: 13
                        }
                    }
                }
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.timeText = Qt.formatDateTime(new Date(), "ddd dd MMM  hh:mm")
    }
}
