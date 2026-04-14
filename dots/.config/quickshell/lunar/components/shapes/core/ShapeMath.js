.pragma library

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
