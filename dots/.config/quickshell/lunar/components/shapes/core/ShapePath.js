.pragma library

.import "ShapeMath.js" as ShapeMath

function traceLinearClosed(ctx, points) {
    if (!points.length)
        return;

    ctx.moveTo(points[0].x, points[0].y);

    for (var i = 1; i < points.length; i++)
        ctx.lineTo(points[i].x, points[i].y);

    ctx.closePath();
}

function traceSmoothClosed(ctx, points) {
    if (!points.length)
        return;

    var start = ShapeMath.midpoint(points[points.length - 1], points[0]);
    ctx.moveTo(start.x, start.y);

    for (var i = 0; i < points.length; i++) {
        var next = ShapeMath.midpoint(points[i], points[(i + 1) % points.length]);
        ctx.quadraticCurveTo(points[i].x, points[i].y, next.x, next.y);
    }

    ctx.closePath();
}

function roundedRectPath(ctx, x, y, w, h, radius) {
    var r = Math.min(radius, w / 2, h / 2);

    ctx.moveTo(x + r, y);
    ctx.lineTo(x + w - r, y);
    ctx.quadraticCurveTo(x + w, y, x + w, y + r);
    ctx.lineTo(x + w, y + h - r);
    ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
    ctx.lineTo(x + r, y + h);
    ctx.quadraticCurveTo(x, y + h, x, y + h - r);
    ctx.lineTo(x, y + r);
    ctx.quadraticCurveTo(x, y, x + r, y);
    ctx.closePath();
}
