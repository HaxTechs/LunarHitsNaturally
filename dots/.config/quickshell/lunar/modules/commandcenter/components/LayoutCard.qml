pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects

import "../../../theme"

Rectangle {
    id: root

    required property var layoutData
    property int cardIndex: 1
    property bool selected: false
    signal activated()

    readonly property string layoutId: root.layoutData.id || ""
    readonly property string layoutName: root.layoutData.name || ""

    // Dynamic Material 3 color definitions harmonized with active wallpaper
    readonly property color inactivePaneColor: Theme.surfaceContainer
    readonly property color activePaneColor: root.selected
        ? Theme.primary
        : Theme.surfaceVariant
    readonly property color dotColor: root.selected
        ? Theme.primaryForeground
        : Qt.alpha(Theme.surfaceVariantForeground, 0.45)

    implicitHeight: 156
    radius: 16

    color: root.selected
        ? Qt.alpha(Theme.surfaceContainer, 0.8)
        : (mouseArea.containsMouse
            ? Qt.alpha(Theme.surfaceContainerHigh, 0.6)
            : Qt.alpha(Theme.surfaceContainerLow, 0.5))

    border.width: root.selected ? 0 : 1
    border.color: root.selected
        ? "transparent"
        : (mouseArea.containsMouse
            ? Qt.alpha(Theme.outline, 0.5)
            : Qt.alpha(Theme.outlineSoft, 0.25))

    scale: mouseArea.pressed ? 0.985 : (mouseArea.containsMouse ? 1.015 : 1.0)

    Behavior on color { ColorAnimation { duration: 160 } }
    Behavior on border.color { ColorAnimation { duration: 160 } }
    Behavior on scale {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    // Glowing drop shadow when selected (radiating evenly around card)
    RectangularShadow {
        visible: root.selected
        anchors.fill: parent
        radius: root.radius
        blur: 28
        spread: 0
        offset: Qt.vector2d(0, 0)
        color: Qt.alpha(Theme.primary, 0.5)
        cached: true
        z: -1
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // ─── Preview Diagram Container ───────────────────────────────────────
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Number indicator in top-right corner
            Text {
                text: root.cardIndex.toString()
                font.pixelSize: 11
                font.weight: Font.Medium
                color: Qt.alpha(Theme.backgroundForeground, 0.35)
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 1
                z: 3
            }

            // 1. Dwindle Diagram
            RowLayout {
                visible: root.layoutId === "dwindle"
                anchors.fill: parent
                spacing: 3

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: Math.round(parent.width * 0.48)
                    radius: 4
                    color: root.activePaneColor
                    Behavior on color { ColorAnimation { duration: 160 } }

                    Rectangle {
                        width: 4
                        height: 4
                        radius: 2
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: 4
                        color: root.dotColor
                    }
                }

                ColumnLayout {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    spacing: 3

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.round(parent.height * 0.48)
                        radius: 4
                        color: root.inactivePaneColor
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 3

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 4
                            color: root.inactivePaneColor
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 4
                            color: root.inactivePaneColor
                        }
                    }
                }
            }

            // 2. Master & Stack Diagram
            RowLayout {
                visible: root.layoutId === "master"
                anchors.fill: parent
                spacing: 3

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: Math.round(parent.width * 0.52)
                    radius: 4
                    color: root.activePaneColor
                    Behavior on color { ColorAnimation { duration: 160 } }

                    Rectangle {
                        width: 4
                        height: 4
                        radius: 2
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: 4
                        color: root.dotColor
                    }
                }

                ColumnLayout {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    spacing: 3

                    Repeater {
                        model: 4
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 4
                            color: root.inactivePaneColor
                        }
                    }
                }
            }

            // 3. Scrolling Diagram
            RowLayout {
                visible: root.layoutId === "scrolling"
                anchors.fill: parent
                spacing: 3

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: Math.round(parent.width * 0.27)
                    radius: 4
                    color: root.inactivePaneColor
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    radius: 4
                    color: root.activePaneColor
                    Behavior on color { ColorAnimation { duration: 160 } }

                    Rectangle {
                        width: 4
                        height: 4
                        radius: 2
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: 4
                        color: root.dotColor
                    }
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: Math.round(parent.width * 0.27)
                    radius: 4
                    color: root.inactivePaneColor
                }
            }

            // 4. Monocle Diagram
            Item {
                visible: root.layoutId === "monocle"
                anchors.fill: parent

                Rectangle {
                    anchors.fill: parent
                    radius: 4
                    color: root.inactivePaneColor
                    opacity: 0.7
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: 4
                    color: root.activePaneColor
                    Behavior on color { ColorAnimation { duration: 160 } }

                    Rectangle {
                        width: 4
                        height: 4
                        radius: 2
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: 4
                        color: root.dotColor
                    }
                }
            }

            // 5. Columns Diagram
            RowLayout {
                visible: root.layoutId === "lua:columns"
                anchors.fill: parent
                spacing: 3

                Repeater {
                    model: 5

                    Rectangle {
                        id: colRect
                        required property int index
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        radius: 4
                        color: colRect.index === 0 ? root.activePaneColor : root.inactivePaneColor
                        Behavior on color { ColorAnimation { duration: 160 } }

                        Rectangle {
                            visible: colRect.index === 0
                            width: 4
                            height: 4
                            radius: 2
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.margins: 4
                            color: root.dotColor
                        }
                    }
                }
            }

            // 6. Grid Diagram
            ColumnLayout {
                visible: root.layoutId === "lua:grid"
                anchors.fill: parent
                spacing: 3

                // Top row (3 columns)
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 3

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 4
                        color: root.activePaneColor
                        Behavior on color { ColorAnimation { duration: 160 } }

                        Rectangle {
                            width: 4
                            height: 4
                            radius: 2
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.margins: 4
                            color: root.dotColor
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 4
                        color: root.inactivePaneColor
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 4
                        color: root.inactivePaneColor
                    }
                }

                // Bottom row (2 columns)
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 3

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 4
                        color: root.inactivePaneColor
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 4
                        color: root.inactivePaneColor
                    }
                }
            }
        }

        // ─── Layout Name Label ───────────────────────────────────────────────
        Text {
            Layout.fillWidth: true
            text: root.layoutName
            color: root.selected ? Theme.primary : Theme.backgroundForeground
            font.pixelSize: 13
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
    }
}
