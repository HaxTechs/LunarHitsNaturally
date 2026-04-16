pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../components"
import "../../components/shapes"
import "../../theme"

Item {
    id: root

    required property string shapeKey
    required property string shapeLabel
    readonly property real previewSize: 216

    implicitWidth: 186 
    implicitHeight: 208

    SurfaceFrame {
        anchors.fill: parent
        padding: 0
        frameRadius: 24
        surfaceOpacity: 0.9

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 152

                MaterialShape {
                    anchors.centerIn: parent
                    width: root.previewSize
                    height: root.previewSize
                    shapeKey: root.shapeKey
                    fillColor: Theme.backgroundForeground
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.outlineSoft
            }

            Text {
                Layout.fillWidth: true
                Layout.minimumHeight: 56
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.shapeLabel
                color: Theme.surfaceForeground
                font.pixelSize: 13
                wrapMode: Text.Wrap
                padding: 10
            }
        }
    }
}
