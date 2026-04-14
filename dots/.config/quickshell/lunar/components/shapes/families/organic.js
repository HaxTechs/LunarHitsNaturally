.pragma library

.import "../core/ShapeGeometry.js" as ShapeGeometry
.import "../core/ShapePath.js" as ShapePath

function draw(ctx, shapeKey, box, cx, cy) {
    switch (shapeKey) {
    case "ghostish":
        drawGhostish(ctx, box);
        return true;
    case "bun":
        drawBun(ctx, box);
        return true;
    case "heart":
        drawHeart(ctx, box);
        return true;
    default:
        return false;
    }
}

function drawGhostish(ctx, box) {
    var points = ShapeGeometry.boxPoints(box, [
        [0.18, 0.96],
        [0.18, 0.38],
        [0.30, 0.12],
        [0.50, 0.04],
        [0.70, 0.12],
        [0.82, 0.38],
        [0.82, 0.96],
        [0.66, 0.86],
        [0.50, 0.98],
        [0.34, 0.86]
    ]);
    ShapePath.traceSmoothClosed(ctx, points);
}

function drawBun(ctx, box) {
    ShapePath.roundedRectPath(ctx, box.x + box.w * 0.18, box.y + box.h * 0.10, box.w * 0.64, box.h * 0.34, box.h * 0.16);
    ShapePath.roundedRectPath(ctx, box.x + box.w * 0.18, box.y + box.h * 0.56, box.w * 0.64, box.h * 0.34, box.h * 0.16);
}

function drawHeart(ctx, box) {
    var x = box.x;
    var y = box.y;
    var w = box.w;
    var h = box.h;

    ctx.moveTo(x + w * 0.5, y + h * 0.92);
    ctx.bezierCurveTo(x + w * 0.16, y + h * 0.60, x + w * 0.04, y + h * 0.28, x + w * 0.28, y + h * 0.16);
    ctx.bezierCurveTo(x + w * 0.42, y + h * 0.08, x + w * 0.48, y + h * 0.20, x + w * 0.50, y + h * 0.28);
    ctx.bezierCurveTo(x + w * 0.52, y + h * 0.20, x + w * 0.58, y + h * 0.08, x + w * 0.72, y + h * 0.16);
    ctx.bezierCurveTo(x + w * 0.96, y + h * 0.28, x + w * 0.84, y + h * 0.60, x + w * 0.50, y + h * 0.92);
    ctx.closePath();
}
