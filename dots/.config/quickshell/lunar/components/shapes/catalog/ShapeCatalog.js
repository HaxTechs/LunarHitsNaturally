.pragma library

var SHAPES = [
    { key: "circle", label: "Circle", family: "basic" },
    { key: "square", label: "Square", family: "basic" },
    { key: "slanted", label: "Slanted", family: "basic" },
    { key: "arch", label: "Arch", family: "basic" },
    { key: "semicircle", label: "Semicircle", family: "basic" },
    { key: "oval", label: "Oval", family: "basic" },
    { key: "pill", label: "Pill", family: "basic" },
    { key: "triangle", label: "Triangle", family: "basic" },
    { key: "arrow", label: "Arrow", family: "basic" },
    { key: "fan", label: "Fan", family: "basic" },
    { key: "diamond", label: "Diamond", family: "polygons" },
    { key: "clamshell", label: "Clamshell", family: "polygons" },
    { key: "pentagon", label: "Pentagon", family: "polygons" },
    { key: "gem", label: "Gem", family: "polygons" },
    { key: "verySunny", label: "Very sunny", family: "expressive" },
    { key: "sunny", label: "Sunny", family: "expressive" },
    { key: "fourSidedCookie", label: "4-sided cookie", family: "expressive" },
    { key: "sixSidedCookie", label: "6-sided cookie", family: "expressive" },
    { key: "sevenSidedCookie", label: "7-sided cookie", family: "expressive" },
    { key: "nineSidedCookie", label: "9-sided cookie", family: "expressive" },
    { key: "twelveSidedCookie", label: "12-sided cookie", family: "expressive" },
    { key: "fourLeafClover", label: "4-leaf clover", family: "expressive" },
    { key: "eightLeafClover", label: "8-leaf clover", family: "expressive" },
    { key: "burst", label: "Burst", family: "expressive" },
    { key: "softBurst", label: "Soft burst", family: "expressive" },
    { key: "boom", label: "Boom", family: "expressive" },
    { key: "softBoom", label: "Soft boom", family: "expressive" },
    { key: "flower", label: "Flower", family: "expressive" },
    { key: "puffy", label: "Puffy", family: "expressive" },
    { key: "puffyDiamond", label: "Puffy diamond", family: "expressive" },
    { key: "ghostish", label: "Ghost-ish", family: "organic" },
    { key: "pixelCircle", label: "Pixel circle", family: "pixel" },
    { key: "pixelTriangle", label: "Pixel triangle", family: "pixel" },
    { key: "bun", label: "Bun", family: "organic" },
    { key: "heart", label: "Heart", family: "organic" }
];

function all() {
    return SHAPES.slice();
}

function find(shapeKey) {
    for (var i = 0; i < SHAPES.length; i++) {
        if (SHAPES[i].key === shapeKey)
            return SHAPES[i];
    }

    return SHAPES[0];
}
