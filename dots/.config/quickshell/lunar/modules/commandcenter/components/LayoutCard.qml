pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../../theme"

Rectangle {
    id: root

    required property var layoutData
    property bool selected: false
    signal activated()

    readonly property string layoutId: root.layoutData.id || ""
    readonly property string layoutName: root.layoutData.name || ""
    readonly property string layoutSubtitle: root.layoutData.subtitle || ""
    readonly property string layoutIcon: root.layoutData.icon || "dashboard"
    readonly property string layoutEngine: root.layoutData.engineType || "Built-in"
    readonly property string layoutDesc: root.layoutData.description || ""

    implicitHeight: 116
    radius: Variables.settingsRowOuterRadius
    color: root.selected
        ? Qt.alpha(Theme.primary, 0.14)
        : (mouseArea.containsMouse
            ? Qt.alpha(Theme.surfaceContainerHigh, 0.65)
            : Qt.alpha(Theme.surfaceContainerLow, 0.55))

    border.width: root.selected ? 1.5 : 1
    border.color: root.selected
        ? Qt.alpha(Theme.primary, 0.85)
        : (mouseArea.containsMouse
            ? Qt.alpha(Theme.outline, 0.6)
            : Qt.alpha(Theme.outlineSoft, 0.35))

    scale: mouseArea.pressed ? 0.985 : (mouseArea.containsMouse ? 1.012 : 1.0)

    Behavior on color { ColorAnimation { duration: 160 } }
    Behavior on border.color { ColorAnimation { duration: 160 } }
    Behavior on scale {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 14

        // Icon container
        Rectangle {
            Layout.preferredWidth: 48
            Layout.preferredHeight: 48
            radius: Variables.radiusMd
            color: root.selected
                ? Qt.alpha(Theme.primary, 0.22)
                : Qt.alpha(Theme.surfaceContainerHighest, 0.7)

            border.width: 1
            border.color: root.selected
                ? Qt.alpha(Theme.primary, 0.5)
                : Qt.alpha(Theme.outlineSoft, 0.2)

            ShellIcon {
                anchors.centerIn: parent
                iconName: root.layoutIcon
                implicitSize: 26
                fill: root.selected ? 1.0 : 0.0
                iconColor: root.selected ? Theme.primary : Theme.backgroundForeground
            }
        }

        // Text details
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 3

            RowLayout {
                spacing: 8

                Text {
                    text: root.layoutName
                    color: root.selected ? Theme.primary : Theme.backgroundForeground
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                // Engine Badge
                Rectangle {
                    radius: Variables.radiusXs
                    implicitHeight: 18
                    implicitWidth: engineLabel.implicitWidth + 10
                    color: root.layoutEngine === "Lua Engine"
                        ? Qt.alpha(Theme.secondary, 0.2)
                        : Qt.alpha(Theme.surfaceContainerHighest, 0.5)

                    Text {
                        id: engineLabel
                        anchors.centerIn: parent
                        text: root.layoutEngine.toUpperCase()
                        color: root.layoutEngine === "Lua Engine"
                            ? Theme.secondary
                            : Qt.alpha(Theme.backgroundForeground, 0.65)
                        font.pixelSize: 9
                        font.weight: Font.Bold
                    }
                }
            }

            Text {
                text: root.layoutSubtitle
                color: Qt.alpha(Theme.backgroundForeground, 0.75)
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            Text {
                Layout.fillWidth: true
                text: root.layoutDesc
                color: Qt.alpha(Theme.backgroundForeground, 0.5)
                font.pixelSize: 11
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }

        // Selection pill indicator
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: root.selected ? 76 : 30
            Layout.preferredHeight: 28
            radius: 14
            color: root.selected
                ? Theme.primary
                : Qt.alpha(Theme.surfaceContainerHighest, 0.5)

            border.width: 1
            border.color: root.selected
                ? Theme.primary
                : Qt.alpha(Theme.outlineSoft, 0.3)

            Behavior on Layout.preferredWidth {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on color { ColorAnimation { duration: 160 } }

            RowLayout {
                anchors.centerIn: parent
                spacing: 4

                ShellIcon {
                    iconName: root.selected ? "check" : "radio_button_unchecked"
                    implicitSize: 16
                    fill: root.selected ? 1.0 : 0.0
                    iconColor: root.selected ? Theme.surface : Qt.alpha(Theme.backgroundForeground, 0.4)
                }

                Text {
                    visible: root.selected
                    text: "ACTIVE"
                    color: Theme.surface
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
            }
        }
    }
}
