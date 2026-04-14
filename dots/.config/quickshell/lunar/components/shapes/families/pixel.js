.pragma library

function draw(ctx, shapeKey, box) {
    switch (shapeKey) {
    case "pixelCircle":
        drawPixelCircle(ctx, box);
        return true;
    case "pixelTriangle":
        drawPixelTriangle(ctx, box);
        return true;
    default:
        return false;
    }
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
