pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "../../components"
import "../../core"
import "../../theme"
import "../../components/shapes/ShapeLibrary.js" as ShapeLibrary
import "."

Item {
    id: root

    readonly property var shapeCatalog: ShapeLibrary.catalog()

    implicitWidth: 980
    implicitHeight: 780

    SurfaceFrame {
        anchors.fill: parent
        padding: 16
        frameRadius: 34
        surfaceOpacity: 0.97

        ColumnLayout {
            anchors.fill: parent
            spacing: 14

            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Lunar Shape Gallery"
                        color: Theme.backgroundForeground
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Text {
                        text: "Material-inspired expressive shape tokens for Lunar"
                        color: Theme.surfaceForeground
                        opacity: 0.72
                        font.pixelSize: 12
                    }
                }

                Button {
                    text: "Close"
                    onClicked: ShapeGalleryState.close()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.outlineSoft
                opacity: 0.8
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                Item {
                    implicitWidth: shapeGrid.implicitWidth
                    implicitHeight: shapeGrid.implicitHeight

                    GridLayout {
                        id: shapeGrid
                        columns: 5
                        columnSpacing: 14
                        rowSpacing: 14

                        Repeater {
                            model: root.shapeCatalog

                            delegate: ShapeGalleryTile {
                                required property var modelData
                                shapeKey: modelData.key
                                shapeLabel: modelData.label
                            }
                        }
                    }
                }
            }
        }
    }
}
