.pragma library

.import "ShapeMath.js" as ShapeMath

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

function ellipsePoints(cx, cy, rx, ry, samples, rotationDeg) {
    var points = [];
    var rotation = ShapeMath.deg2rad(rotationDeg || 0);

    for (var i = 0; i < samples; i++) {
        var t = (Math.PI * 2 * i) / samples;
        points.push(ShapeMath.rotatePoint({
            x: cx + Math.cos(t) * rx,
            y: cy + Math.sin(t) * ry
        }, cx, cy, rotation));
    }

    return points;
}

function superellipsePoints(cx, cy, rx, ry, exponent, samples, rotationDeg) {
    var points = [];
    var rotation = ShapeMath.deg2rad(rotationDeg || 0);

    for (var i = 0; i < samples; i++) {
        var t = (Math.PI * 2 * i) / samples;
        var ct = Math.cos(t);
        var st = Math.sin(t);
        var x = Math.sign(ct) * Math.pow(Math.abs(ct), 2 / exponent);
        var y = Math.sign(st) * Math.pow(Math.abs(st), 2 / exponent);

        points.push(ShapeMath.rotatePoint({
            x: cx + rx * x,
            y: cy + ry * y
        }, cx, cy, rotation));
    }

    return points;
}

function polygonPoints(cx, cy, sides, rx, ry, rotationDeg, radiusScales) {
    var points = [];
    var rotation = ShapeMath.deg2rad(rotationDeg || 0);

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
    var rotation = ShapeMath.deg2rad(rotationDeg || 0);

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
    var rotation = ShapeMath.deg2rad(rotationDeg || 0);
    var steps = samples || 180;
    var exponent = power || 1;

    for (var i = 0; i < steps; i++) {
        var t = (Math.PI * 2 * i) / steps;
        var wave = Math.cos(lobes * t);
        wave = Math.sign(wave) * Math.pow(Math.abs(wave), exponent);

        var scale = 1 + amplitude * wave;
        points.push(ShapeMath.rotatePoint({
            x: cx + Math.cos(t) * rx * scale,
            y: cy + Math.sin(t) * ry * scale
        }, cx, cy, rotation));
    }

    return points;
}
