.pragma library

.import "../core/ShapeGeometry.js" as ShapeGeometry
.import "../core/ShapePath.js" as ShapePath

function draw(ctx, shapeKey, box, cx, cy) {
    switch (shapeKey) {
    case "verySunny":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.25, box.h * 0.25, 10, 0.22, -90, 220, 1.5));
        return true;
    case "sunny":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.26, box.h * 0.26, 8, 0.18, -90, 220, 1.3));
        return true;
    case "fourSidedCookie":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 4, 0.16, 45, 180, 1.4));
        return true;
    case "sixSidedCookie":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 6, 0.12, -90, 180, 1.3));
        return true;
    case "sevenSidedCookie":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 7, 0.11, -90, 200, 1.2));
        return true;
    case "nineSidedCookie":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 9, 0.09, -90, 220, 1.15));
        return true;
    case "twelveSidedCookie":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 12, 0.07, -90, 240, 1.1));
        return true;
    case "fourLeafClover":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.24, box.h * 0.24, 4, 0.34, 45, 180, 1.2));
        return true;
    case "eightLeafClover":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.24, box.h * 0.24, 8, 0.22, -90, 220, 1.2));
        return true;
    case "burst":
        ShapePath.traceLinearClosed(ctx, ShapeGeometry.starPoints(cx, cy, 10, box.w * 0.33, box.h * 0.33, box.w * 0.17, box.h * 0.17, -90));
        return true;
    case "softBurst":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.starPoints(cx, cy, 10, box.w * 0.31, box.h * 0.31, box.w * 0.22, box.h * 0.22, -90));
        return true;
    case "boom":
        ShapePath.traceLinearClosed(ctx, ShapeGeometry.starPoints(cx, cy, 16, box.w * 0.35, box.h * 0.35, box.w * 0.12, box.h * 0.12, -90));
        return true;
    case "softBoom":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.starPoints(cx, cy, 16, box.w * 0.32, box.h * 0.32, box.w * 0.20, box.h * 0.20, -90));
        return true;
    case "flower":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.23, box.h * 0.23, 8, 0.26, -90, 220, 1.0));
        return true;
    case "puffy":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.25, box.h * 0.22, 9, 0.17, -90, 220, 1.0));
        return true;
    case "puffyDiamond":
        ShapePath.traceSmoothClosed(ctx, ShapeGeometry.wavePoints(cx, cy, box.w * 0.22, box.h * 0.22, 4, 0.26, 45, 180, 0.9));
        return true;
    default:
        return false;
    }
}
