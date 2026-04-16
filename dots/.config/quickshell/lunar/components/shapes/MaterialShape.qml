import QtQuick

import "vendor/roundedpolygon" as RoundedPolygon
import "ShapeResolver.js" as ShapeResolver

Item {
    id: root

    property string shapeKey: "circle"
    property color fillColor: "#000000"
    property real shapeRotation: 0
    property real insetRatio: 0.2
    property bool preserveAspectRatio: true
    property alias morphAnimation: shapeCanvas.animation
    property alias debug: shapeCanvas.debug

    implicitWidth: 96
    implicitHeight: 96

    RoundedPolygon.ShapeCanvas {
        id: shapeCanvas
        anchors.fill: parent
        anchors.margins: Math.min(root.width, root.height) * root.insetRatio

        color: root.fillColor
        rotation: root.shapeRotation
        polygonIsNormalized: true
        preserveAspectRatio: root.preserveAspectRatio
        roundedPolygon: ShapeResolver.roundedPolygon(root.shapeKey)
    }
}
