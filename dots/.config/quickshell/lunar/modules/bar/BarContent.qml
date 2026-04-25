pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../components"
import "../../theme"
import "."
import "sections"

Item {
    id: root

    required property string shapeKey
    required property real surfaceOpacity
    property bool verticalMode: false
    readonly property string effectiveShapeKey: (root.verticalMode && root.shapeKey === "slanted")
        ? "clamshell"
        : root.shapeKey

    readonly property real contentLeftPadding: {
        switch (root.effectiveShapeKey) {
        case "clamshell":
            return root.verticalMode ? 10 : 28
        case "fan":
            return 30
        case "arch":
            return 22
        case "pill":
            return 20
        default:
            return 22
        }
    }

    readonly property real contentRightPadding: {
        switch (root.effectiveShapeKey) {
        case "clamshell":
            return root.verticalMode ? 10 : 28
        case "fan":
            return 34
        case "arch":
            return 22
        case "pill":
            return 20
        default:
            return 22
        }
    }

    implicitWidth: root.verticalMode ? BarMetrics.sideThickness : shell.implicitWidth
    implicitHeight: shell.implicitHeight

    BarShapeSurface {
        id: shell
        anchors.fill: parent
        shapeKey: root.effectiveShapeKey
        verticalMode: root.verticalMode
        fillColor: Theme.surface
        borderColor: Qt.alpha(Theme.primary, 0.78)
        borderWidth: 1.3
        surfaceOpacity: root.surfaceOpacity
        contentLeftPadding: root.verticalMode ? 10 : root.contentLeftPadding
        contentRightPadding: root.verticalMode ? 10 : root.contentRightPadding
        contentTopPadding: root.verticalMode ? 18 : 8
        contentBottomPadding: root.verticalMode ? 18 : 8

        RowLayout {
            id: horizontalBarContent
            anchors.fill: parent
            spacing: 14
            visible: !root.verticalMode

            Item {
                Layout.fillWidth: true
                implicitWidth: 1
                implicitHeight: 1
            }

            ClockSection {}
        }

        ColumnLayout {
            id: verticalBarContent
            anchors.fill: parent
            spacing: 14
            visible: root.verticalMode

            Item {
                Layout.fillHeight: true
                implicitWidth: 1
                implicitHeight: 1
            }

            Item {
                Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
                implicitWidth: rotatedClock.implicitWidth
                implicitHeight: rotatedClock.implicitHeight

                Item {
                    id: rotatedClock
                    anchors.centerIn: parent
                    implicitWidth: clockChip.implicitHeight
                    implicitHeight: clockChip.implicitWidth

                    ClockSection {
                        id: clockChip
                        anchors.centerIn: parent
                        rotation: -90
                        transformOrigin: Item.Center
                    }
                }
            }
        }
    }
}
