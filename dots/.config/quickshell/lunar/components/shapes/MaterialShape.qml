import QtQuick
import QtQuick.Shapes

import "families"
import "core"

Item {
    id: root

    property string shapeKey: "circle"
    property color fillColor: "#000000"
    property real shapeRotation: 0
    readonly property rect shapeBox: Qt.rect(
        (width - Math.min(width, height)) / 2 + Math.min(width, height) * 0.08,
        (height - Math.min(width, height)) / 2 + Math.min(width, height) * 0.08,
        Math.min(width, height) * 0.84,
        Math.min(width, height) * 0.84
    )
    readonly property real shapeCenterX: shapeBox.x + shapeBox.width / 2
    readonly property real shapeCenterY: shapeBox.y + shapeBox.height / 2
    readonly property real intrinsicRotation: resolveIntrinsicRotation()
    readonly property string pathData: resolvePath()

    implicitWidth: 96
    implicitHeight: 96

    BasicShapeBuilder {
        id: basicBuilder
    }

    PolygonShapeBuilder {
        id: polygonBuilder
    }

    ExpressiveShapeBuilder {
        id: expressiveBuilder
    }

    OrganicShapeBuilder {
        id: organicBuilder
    }

    PixelShapeBuilder {
        id: pixelBuilder
    }

    Shape {
        id: shape
        anchors.fill: parent
        asynchronous: true
        containsMode: Shape.FillContains
        preferredRendererType: Shape.CurveRenderer
        layer.enabled: true
        layer.samples: 4
        layer.smooth: true

        transform: Rotation {
            angle: root.shapeRotation + root.intrinsicRotation
            origin.x: root.width / 2
            origin.y: root.height / 2
        }

        ShapePath {
            fillColor: root.fillColor
            strokeWidth: 0
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.pathData
            }
        }
    }

    function resolvePath() {
        const builders = [
            basicBuilder,
            polygonBuilder,
            expressiveBuilder,
            organicBuilder,
            pixelBuilder
        ]

        for (let index = 0; index < builders.length; index++) {
            if (builders[index].canHandle(root.shapeKey))
                return builders[index].buildPath(root.shapeBox, root.shapeKey, root.shapeCenterX, root.shapeCenterY)
        }

        return basicBuilder.buildPath(root.shapeBox, "circle", root.shapeCenterX, root.shapeCenterY)
    }

    function resolveIntrinsicRotation() {
        return basicBuilder.rotationFor(root.shapeKey)
    }
}
