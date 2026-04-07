pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../components"
import "."
import "sections"

Item {
    id: root

    required property real frameRadius
    required property string screenName
    required property bool showScreenName
    required property real surfaceOpacity

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight

    SurfaceFrame {
        id: frame
        anchors.fill: parent
        frameRadius: root.frameRadius
        surfaceOpacity: root.surfaceOpacity

        RowLayout {
            spacing: 14

            BrandSection {
                screenName: root.screenName
                showScreenName: root.showScreenName
            }

            Item {
                Layout.fillWidth: true
                implicitWidth: 1
                implicitHeight: 1
            }

            ClockSection {}
        }
    }
}
