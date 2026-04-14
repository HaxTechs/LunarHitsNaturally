.pragma library

.import "../core/ShapeGeometry.js" as ShapeGeometry
.import "../core/ShapePath.js" as ShapePath

function draw(ctx, shapeKey, box, cx, cy) {
    switch (shapeKey) {
    case "circle":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.ellipsePoints(cx, cy, box.w * 0.34, box.h * 0.34, 120, 0));
        return true;
    case "square":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.superellipsePoints(cx, cy, box.w * 0.34, box.h * 0.34, 5.5, 120, 0));
        return true;
    case "slanted":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.boxPoints(box, [
            [0.20, 0.10],
            [0.84, 0.06],
            [0.78, 0.92],
            [0.14, 0.96]
        ]));
        return true;
    case "arch":
        drawArch(ctx, box);
        return true;
    case "semicircle":
        drawSemicircle(ctx, box);
        return true;
    case "oval":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.ellipsePoints(cx, cy, box.w * 0.36, box.h * 0.25, 120, -28));
        return true;
    case "pill":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.superellipsePoints(cx, cy, box.w * 0.33, box.h * 0.24, 7, 120, -36));
        return true;
    case "triangle":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.polygonPoints(cx, cy, 3, box.w * 0.30, box.h * 0.29, -90));
        return true;
    case "arrow":
        drawArrow(ctx, box);
        return true;
    case "fan":
        drawFan(ctx, box);
        return true;
    default:
        return false;
    }
}

function drawArch(ctx, box) {
    var points = ShapeGeometry.boxPoints(box, [
        [0.18, 0.98],
        [0.18, 0.42],
        [0.28, 0.16],
        [0.50, 0.02],
        [0.72, 0.16],
        [0.82, 0.42],
        [0.82, 0.98]
    ]);
    ShapePath.traceSmoothClosed(ctx, points);
}

function drawSemicircle(ctx, box) {
    var points = [];
    var cx = box.x + box.w / 2;
    var cy = box.y + box.h * 0.92;
    var rx = box.w * 0.34;
    var ry = box.h * 0.38;

    for (var i = 0; i <= 80; i++) {
        var t = Math.PI - (Math.PI * i) / 80;
        points.push({
            x: cx + Math.cos(t) * rx,
            y: cy - Math.sin(t) * ry
        });
    }

    points.push({ x: cx + rx, y: cy });
    points.push({ x: cx - rx, y: cy });
    ShapePath.traceLinearClosed(ctx, points);
}

function drawFan(ctx, box) {
    var points = ShapeGeometry.boxPoints(box, [
        [0.18, 0.82],
        [0.18, 0.44],
        [0.32, 0.18],
        [0.72, 0.18],
        [0.86, 0.32],
        [0.86, 0.82]
    ]);
    ShapePath.traceSmoothClosed(ctx, points);
}

function drawArrow(ctx, box) {
    var points = ShapeGeometry.boxPoints(box, [
        [0.50, 0.04],
        [0.76, 0.34],
        [0.84, 0.58],
        [0.68, 0.86],
        [0.54, 0.82],
        [0.50, 0.92],
        [0.46, 0.82],
        [0.32, 0.86],
        [0.16, 0.58],
        [0.24, 0.34]
    ]);
    ShapePath.traceSmoothClosed(ctx, points);
}
