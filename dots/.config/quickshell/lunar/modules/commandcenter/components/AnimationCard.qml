pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../components"
import "../../../components/nav"
import "../../../theme"

Rectangle {
    id: root

    required property var presetData
    property bool selected: false
    signal activated()

    readonly property string presetId: root.presetData.id || ""
    readonly property string presetName: root.presetData.name || ""
    readonly property string presetSubtitle: root.presetData.subtitle || ""
    readonly property string presetIcon: root.presetData.icon || "motion_photos_auto"
    readonly property string presetBadge: root.presetData.badge || ""
    readonly property string presetCurves: root.presetData.curves || ""
    readonly property string presetDesc: root.presetData.description || ""

    clip: true
    implicitHeight: 110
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
        anchors.margins: 12
        spacing: 10

        // Icon container
        Rectangle {
            Layout.preferredWidth: 42
            Layout.preferredHeight: 42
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
                iconName: root.presetIcon
                implicitSize: 24
                fill: root.selected ? 1.0 : 0.0
                iconColor: root.selected ? Theme.primary : Theme.backgroundForeground
            }
        }

        // Text details
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    Layout.fillWidth: true
                    text: root.presetName
                    color: root.selected ? Theme.primary : Theme.backgroundForeground
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                // Badge
                Rectangle {
                    visible: root.presetBadge !== ""
                    radius: Variables.radiusXs
                    implicitHeight: 17
                    implicitWidth: badgeLabel.implicitWidth + 8
                    color: (root.presetBadge === "Recommended" || root.presetBadge === "Top Pick")
                        ? Qt.alpha(Theme.primary, 0.22)
                        : Qt.alpha(Theme.secondary, 0.2)

                    Text {
                        id: badgeLabel
                        anchors.centerIn: parent
                        text: root.presetBadge.toUpperCase()
                        color: (root.presetBadge === "Recommended" || root.presetBadge === "Top Pick")
                            ? Theme.primary
                            : Theme.secondary
                        font.pixelSize: 9
                        font.weight: Font.Bold
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: root.presetSubtitle
                color: Qt.alpha(Theme.backgroundForeground, 0.75)
                font.pixelSize: 11
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: root.presetDesc
                color: Qt.alpha(Theme.backgroundForeground, 0.5)
                font.pixelSize: 11
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }

        // Selection pill indicator
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: root.selected ? 70 : 28
            Layout.preferredHeight: 26
            radius: 13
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
                spacing: 3

                ShellIcon {
                    iconName: root.selected ? "check" : "radio_button_unchecked"
                    implicitSize: 15
                    fill: root.selected ? 1.0 : 0.0
                    iconColor: root.selected ? Theme.surface : Qt.alpha(Theme.backgroundForeground, 0.4)
                }

                Text {
                    visible: root.selected
                    text: "ACTIVE"
                    color: Theme.surface
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }
        }
    }
}
