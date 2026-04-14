import QtQuick

import "ShapeLibrary.js" as ShapeLibrary

Item {
    id: root

    property string shapeKey: "circle"
    property color fillColor: "#000000"
    property real shapeRotation: 0

    implicitWidth: 96
    implicitHeight: 96

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.save()
            ctx.translate(width / 2, height / 2)
            ctx.rotate(root.shapeRotation * Math.PI / 180)
            ctx.translate(-width / 2, -height / 2)
            ctx.fillStyle = root.fillColor
            ShapeLibrary.drawShape(ctx, root.shapeKey, width, height)
            ctx.fill()
            ctx.restore()
        }
    }

    onShapeKeyChanged: canvas.requestPaint()
    onFillColorChanged: canvas.requestPaint()
    onShapeRotationChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
}
