pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import "../../../components"
import "../../../theme"

SurfaceFrame {
    id: root

    required property string title
    property string subtitle: ""
    default property alias content: contentColumn.data

    Layout.fillWidth: true
    padding: 1
    frameRadius: Variables.radiusPanel
    surfaceOpacity: 0.92

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Variables.spaceMd
        spacing: Variables.spaceMd

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            Text {
                text: root.title
                color: Theme.backgroundForeground
                font.pixelSize: 15
                font.weight: Font.DemiBold
                renderType: Text.NativeRendering
            }

            Text {
                visible: root.subtitle.length > 0
                text: root.subtitle
                color: Theme.surfaceForeground
                opacity: 0.72
                font.pixelSize: 12
                wrapMode: Text.Wrap
                renderType: Text.NativeRendering
            }
        }

        ColumnLayout {
            id: contentColumn
            Layout.fillWidth: true
            spacing: Variables.spaceSm
        }
    }
}
