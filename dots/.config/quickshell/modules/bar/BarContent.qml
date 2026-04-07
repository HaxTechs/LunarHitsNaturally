pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../components"
import "."
import "sections"

Item {
    id: root

    required property string screenName

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight

    SurfaceFrame {
        id: frame
        anchors.fill: parent

        RowLayout {
            spacing: 14

            BrandSection {
                screenName: root.screenName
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
