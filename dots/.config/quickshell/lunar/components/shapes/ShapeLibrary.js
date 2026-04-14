.pragma library

var CATALOG = [
    { key: "circle", label: "Circle" },
    { key: "square", label: "Square" },
    { key: "slanted", label: "Slanted" },
    { key: "arch", label: "Arch" },
    { key: "semicircle", label: "Semicircle" },
    { key: "oval", label: "Oval" },
    { key: "pill", label: "Pill" },
    { key: "triangle", label: "Triangle" },
    { key: "arrow", label: "Arrow" },
    { key: "fan", label: "Fan" },
    { key: "diamond", label: "Diamond" },
    { key: "clamshell", label: "Clamshell" },
    { key: "pentagon", label: "Pentagon" },
    { key: "gem", label: "Gem" },
    { key: "verySunny", label: "Very sunny" },
    { key: "sunny", label: "Sunny" },
    { key: "fourSidedCookie", label: "4-sided cookie" },
    { key: "sixSidedCookie", label: "6-sided cookie" },
    { key: "sevenSidedCookie", label: "7-sided cookie" },
    { key: "nineSidedCookie", label: "9-sided cookie" },
    { key: "twelveSidedCookie", label: "12-sided cookie" },
    { key: "fourLeafClover", label: "4-leaf clover" },
    { key: "eightLeafClover", label: "8-leaf clover" },
    { key: "burst", label: "Burst" },
    { key: "softBurst", label: "Soft burst" },
    { key: "boom", label: "Boom" },
    { key: "softBoom", label: "Soft boom" },
    { key: "flower", label: "Flower" },
    { key: "puffy", label: "Puffy" },
    { key: "puffyDiamond", label: "Puffy diamond" },
    { key: "ghostish", label: "Ghost-ish" },
    { key: "pixelCircle", label: "Pixel circle" },
    { key: "pixelTriangle", label: "Pixel triangle" },
    { key: "bun", label: "Bun" },
    { key: "heart", label: "Heart" }
];

function catalog() {
    return CATALOG.slice();
}

function deg2rad(deg) {
    return deg * Math.PI / 180;
}

function rotatePoint(point, cx, cy, angleRad) {
    var dx = point.x - cx;
    var dy = point.y - cy;

    return {
        x: cx + dx * Math.cos(angleRad) - dy * Math.sin(angleRad),
        y: cy + dx * Math.sin(angleRad) + dy * Math.cos(angleRad)
    };
}

function midpoint(a, b) {
    return {
        x: (a.x + b.x) / 2,
        y: (a.y + b.y) / 2
    };
}

function boxPoint(box, x, y) {
    return {
        x: box.x + box.w * x,
        y: box.y + box.h * y
    };
}

function boxPoints(box, pairs) {
    return pairs.map(function(pair) {
        return boxPoint(box, pair[0], pair[1]);
    });
}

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

    var start = midpoint(points[points.length - 1], points[0]);
    ctx.moveTo(start.x, start.y);

    for (var i = 0; i < points.length; i++) {
        var next = midpoint(points[i], points[(i + 1) % points.length]);
        ctx.quadraticCurveTo(points[i].x, points[i].y, next.x, next.y);
    }

    ctx.closePath();
}

function ellipsePoints(cx, cy, rx, ry, samples, rotationDeg) {
    var points = [];
    var rotation = deg2rad(rotationDeg || 0);

    for (var i = 0; i < samples; i++) {
        var t = (Math.PI * 2 * i) / samples;
        points.push(rotatePoint({
            x: cx + Math.cos(t) * rx,
            y: cy + Math.sin(t) * ry
        }, cx, cy, rotation));
    }

    return points;
}

function superellipsePoints(cx, cy, rx, ry, exponent, samples, rotationDeg) {
    var points = [];
    var rotation = deg2rad(rotationDeg || 0);

    for (var i = 0; i < samples; i++) {
        var t = (Math.PI * 2 * i) / samples;
        var ct = Math.cos(t);
        var st = Math.sin(t);
        var x = Math.sign(ct) * Math.pow(Math.abs(ct), 2 / exponent);
        var y = Math.sign(st) * Math.pow(Math.abs(st), 2 / exponent);

        points.push(rotatePoint({
            x: cx + rx * x,
            y: cy + ry * y
        }, cx, cy, rotation));
    }

    return points;
}

function polygonPoints(cx, cy, sides, rx, ry, rotationDeg, radiusScales) {
    var points = [];
    var rotation = deg2rad(rotationDeg || 0);

    for (var i = 0; i < sides; i++) {
        var scale = radiusScales ? radiusScales[i % radiusScales.length] : 1;
        var t = rotation + (Math.PI * 2 * i) / sides;
        points.push({
            x: cx + Math.cos(t) * rx * scale,
            y: cy + Math.sin(t) * ry * scale
        });
    }

    return points;
}

function starPoints(cx, cy, spikes, outerRx, outerRy, innerRx, innerRy, rotationDeg) {
    var points = [];
    var rotation = deg2rad(rotationDeg || 0);

    for (var i = 0; i < spikes * 2; i++) {
        var outer = i % 2 === 0;
        var radiusX = outer ? outerRx : innerRx;
        var radiusY = outer ? outerRy : innerRy;
        var t = rotation + (Math.PI * i) / spikes;

        points.push({
            x: cx + Math.cos(t) * radiusX,
            y: cy + Math.sin(t) * radiusY
        });
    }

    return points;
}

function wavePoints(cx, cy, rx, ry, lobes, amplitude, rotationDeg, samples, power) {
    var points = [];
    var rotation = deg2rad(rotationDeg || 0);
    var steps = samples || 180;
    var exponent = power || 1;

    for (var i = 0; i < steps; i++) {
        var t = (Math.PI * 2 * i) / steps;
        var wave = Math.cos(lobes * t);
        wave = Math.sign(wave) * Math.pow(Math.abs(wave), exponent);

        var scale = 1 + amplitude * wave;
        points.push(rotatePoint({
            x: cx + Math.cos(t) * rx * scale,
            y: cy + Math.sin(t) * ry * scale
        }, cx, cy, rotation));
    }

    return points;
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

function drawPixelCircle(ctx, box) {
    var grid = 12;
    var cell = Math.floor(Math.min(box.w, box.h) / grid);
    var size = cell * grid;
    var startX = box.x + (box.w - size) / 2;
    var startY = box.y + (box.h - size) / 2;
    var radius = grid / 2 - 0.55;
    var center = (grid - 1) / 2;

    for (var row = 0; row < grid; row++) {
        for (var col = 0; col < grid; col++) {
            var dx = col - center;
            var dy = row - center;
            if (Math.sqrt(dx * dx + dy * dy) <= radius)
                ctx.rect(startX + col * cell, startY + row * cell, cell, cell);
        }
    }
}

function drawPixelTriangle(ctx, box) {
    var grid = 12;
    var cell = Math.floor(Math.min(box.w, box.h) / grid);
    var width = cell * grid;
    var height = cell * grid;
    var startX = box.x + (box.w - width) / 2;
    var startY = box.y + (box.h - height) / 2;

    for (var row = 0; row < grid; row++) {
        var normalizedY = row / (grid - 1);
        var fillCols = Math.ceil((normalizedY + 0.05) * (grid * 0.9));
        var offset = Math.floor((grid - fillCols) / 2);

        for (var col = offset; col < offset + fillCols; col++)
            ctx.rect(startX + col * cell, startY + row * cell, cell, cell);
    }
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

function drawGhostish(ctx, box) {
    var points = boxPoints(box, [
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
    traceSmoothClosed(ctx, points);
}

function drawArch(ctx, box) {
    var points = boxPoints(box, [
        [0.18, 0.98],
        [0.18, 0.42],
        [0.28, 0.16],
        [0.50, 0.02],
        [0.72, 0.16],
        [0.82, 0.42],
        [0.82, 0.98]
    ]);
    traceSmoothClosed(ctx, points);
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
    traceLinearClosed(ctx, points);
}

function drawFan(ctx, box) {
    var points = boxPoints(box, [
        [0.18, 0.82],
        [0.18, 0.44],
        [0.32, 0.18],
        [0.72, 0.18],
        [0.86, 0.32],
        [0.86, 0.82]
    ]);
    traceSmoothClosed(ctx, points);
}

function drawArrow(ctx, box) {
    var points = boxPoints(box, [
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
    traceSmoothClosed(ctx, points);
}

function drawBun(ctx, box) {
    roundedRectPath(ctx, box.x + box.w * 0.18, box.y + box.h * 0.10, box.w * 0.64, box.h * 0.34, box.h * 0.16);
    roundedRectPath(ctx, box.x + box.w * 0.18, box.y + box.h * 0.56, box.w * 0.64, box.h * 0.34, box.h * 0.16);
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

    ctx.beginPath();

    switch (shapeKey) {
    case "circle":
        traceSmoothClosed(ctx, ellipsePoints(cx, cy, box.w * 0.34, box.h * 0.34, 120, 0));
        break;
    case "square":
        traceSmoothClosed(ctx, superellipsePoints(cx, cy, box.w * 0.34, box.h * 0.34, 5.5, 120, 0));
        break;
    case "slanted":
        traceSmoothClosed(ctx, boxPoints(box, [
            [0.20, 0.10],
            [0.84, 0.06],
            [0.78, 0.92],
            [0.14, 0.96]
        ]));
        break;
    case "arch":
        drawArch(ctx, box);
        break;
    case "semicircle":
        drawSemicircle(ctx, box);
        break;
    case "oval":
        traceSmoothClosed(ctx, ellipsePoints(cx, cy, box.w * 0.36, box.h * 0.25, 120, -28));
        break;
    case "pill":
        traceSmoothClosed(ctx, superellipsePoints(cx, cy, box.w * 0.33, box.h * 0.24, 7, 120, -36));
        break;
    case "triangle":
        traceSmoothClosed(ctx, polygonPoints(cx, cy, 3, box.w * 0.30, box.h * 0.29, -90));
        break;
    case "arrow":
        drawArrow(ctx, box);
        break;
    case "fan":
        drawFan(ctx, box);
        break;
    case "diamond":
        traceSmoothClosed(ctx, polygonPoints(cx, cy, 4, box.w * 0.26, box.h * 0.34, 45));
        break;
    case "clamshell":
        traceSmoothClosed(ctx, polygonPoints(cx, cy, 6, box.w * 0.37, box.h * 0.26, 0));
        break;
    case "pentagon":
        traceSmoothClosed(ctx, polygonPoints(cx, cy, 5, box.w * 0.31, box.h * 0.31, -90));
        break;
    case "gem":
        traceSmoothClosed(ctx, polygonPoints(cx, cy, 6, box.w * 0.31, box.h * 0.31, -90, [1.04, 0.94, 1.00, 1.05, 0.92, 0.98]));
        break;
    case "verySunny":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.25, box.h * 0.25, 10, 0.22, -90, 220, 1.5));
        break;
    case "sunny":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.26, box.h * 0.26, 8, 0.18, -90, 220, 1.3));
        break;
    case "fourSidedCookie":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 4, 0.16, 45, 180, 1.4));
        break;
    case "sixSidedCookie":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 6, 0.12, -90, 180, 1.3));
        break;
    case "sevenSidedCookie":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 7, 0.11, -90, 200, 1.2));
        break;
    case "nineSidedCookie":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 9, 0.09, -90, 220, 1.15));
        break;
    case "twelveSidedCookie":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.29, box.h * 0.29, 12, 0.07, -90, 240, 1.1));
        break;
    case "fourLeafClover":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.24, box.h * 0.24, 4, 0.34, 45, 180, 1.2));
        break;
    case "eightLeafClover":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.24, box.h * 0.24, 8, 0.22, -90, 220, 1.2));
        break;
    case "burst":
        traceLinearClosed(ctx, starPoints(cx, cy, 10, box.w * 0.33, box.h * 0.33, box.w * 0.17, box.h * 0.17, -90));
        break;
    case "softBurst":
        traceSmoothClosed(ctx, starPoints(cx, cy, 10, box.w * 0.31, box.h * 0.31, box.w * 0.22, box.h * 0.22, -90));
        break;
    case "boom":
        traceLinearClosed(ctx, starPoints(cx, cy, 16, box.w * 0.35, box.h * 0.35, box.w * 0.12, box.h * 0.12, -90));
        break;
    case "softBoom":
        traceSmoothClosed(ctx, starPoints(cx, cy, 16, box.w * 0.32, box.h * 0.32, box.w * 0.20, box.h * 0.20, -90));
        break;
    case "flower":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.23, box.h * 0.23, 8, 0.26, -90, 220, 1.0));
        break;
    case "puffy":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.25, box.h * 0.22, 9, 0.17, -90, 220, 1.0));
        break;
    case "puffyDiamond":
        traceSmoothClosed(ctx, wavePoints(cx, cy, box.w * 0.22, box.h * 0.22, 4, 0.26, 45, 180, 0.9));
        break;
    case "ghostish":
        drawGhostish(ctx, box);
        break;
    case "pixelCircle":
        drawPixelCircle(ctx, box);
        break;
    case "pixelTriangle":
        drawPixelTriangle(ctx, box);
        break;
    case "bun":
        drawBun(ctx, box);
        break;
    case "heart":
        drawHeart(ctx, box);
        break;
    default:
        traceSmoothClosed(ctx, ellipsePoints(cx, cy, box.w * 0.34, box.h * 0.34, 120, 0));
        break;
    }
}
