.pragma library

.import "catalog/ShapeCatalog.js" as ShapeCatalog
.import "core/ShapeGeometry.js" as ShapeGeometry
.import "core/ShapePath.js" as ShapePath
.import "families/basic.js" as BasicShapes
.import "families/polygons.js" as PolygonShapes
.import "families/expressive.js" as ExpressiveShapes
.import "families/organic.js" as OrganicShapes
.import "families/pixel.js" as PixelShapes

var FAMILIES = [
    BasicShapes,
    PolygonShapes,
    ExpressiveShapes,
    OrganicShapes,
    PixelShapes
];

function catalog() {
    return ShapeCatalog.all();
}

function drawShape(ctx, shapeKey, width, height) {
    var size = Math.min(width, height);
    var box = {
        x: (width - size) / 2 + size * 0.08,
        y: (height - size) / 2 + size * 0.08,
        w: size * 0.84,
        h: size * 0.84
    };
    var cx = box.x + box.w / 2;
    var cy = box.y + box.h / 2;
    var entry = ShapeCatalog.find(shapeKey);

    ctx.beginPath();

    for (var i = 0; i < FAMILIES.length; i++) {
        if (FAMILIES[i].draw(ctx, entry.key, box, cx, cy))
            return;
    }

    ShapePath.traceSmoothClosed(ctx, ShapeGeometry.ellipsePoints(cx, cy, box.w * 0.34, box.h * 0.34, 120, 0));
}
