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

    readonly property real contentLeftPadding: {
        switch (root.shapeKey) {
        case "slanted":
            return 34
        case "clamshell":
            return 28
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
        switch (root.shapeKey) {
        case "slanted":
            return 26
        case "clamshell":
            return 28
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

    implicitWidth: shell.implicitWidth
    implicitHeight: shell.implicitHeight

    BarShapeSurface {
        id: shell
        anchors.fill: parent
        shapeKey: root.shapeKey
        fillColor: Theme.surface
        borderColor: Qt.alpha(Theme.primary, 0.78)
        borderWidth: 1.3
        surfaceOpacity: root.surfaceOpacity
        contentLeftPadding: root.contentLeftPadding
        contentRightPadding: root.contentRightPadding
        contentTopPadding: 8
        contentBottomPadding: 8

        RowLayout {
            anchors.fill: parent
            spacing: 14

            Item {
                Layout.fillWidth: true
                implicitWidth: 1
                implicitHeight: 1
            }

            ClockSection {}
        }
    }
}
