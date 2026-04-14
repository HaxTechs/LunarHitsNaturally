.pragma library

.import "../core/ShapeGeometry.js" as ShapeGeometry
.import "../core/ShapePath.js" as ShapePath

function draw(ctx, shapeKey, box, cx, cy) {
    switch (shapeKey) {
    case "diamond":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.polygonPoints(cx, cy, 4, box.w * 0.26, box.h * 0.34, 45));
        return true;
    case "clamshell":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.polygonPoints(cx, cy, 6, box.w * 0.37, box.h * 0.26, 0));
        return true;
    case "pentagon":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.polygonPoints(cx, cy, 5, box.w * 0.31, box.h * 0.31, -90));
        return true;
    case "gem":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.polygonPoints(cx, cy, 6, box.w * 0.31, box.h * 0.31, -90, [1.04, 0.94, 1.00, 1.05, 0.92, 0.98]));
        return true;
    default:
        return false;
    }
}
