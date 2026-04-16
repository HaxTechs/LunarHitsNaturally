import QtQuick

import "../core"

QtObject {
    id: root

    readonly property GeometryHelper geometry: GeometryHelper {}

    function canHandle(shapeKey) {
        return [
            "verySunny",
            "sunny",
            "fourSidedCookie",
            "sixSidedCookie",
            "sevenSidedCookie",
            "nineSidedCookie",
            "twelveSidedCookie",
            "fourLeafClover",
            "eightLeafClover",
            "burst",
            "softBurst",
            "boom",
            "softBoom",
            "flower",
            "puffy",
            "puffyDiamond"
        ].includes(shapeKey)
    }

    function buildPath(box, shapeKey, cx, cy) {
        switch (shapeKey) {
        case "verySunny":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.25, box.height * 0.25, 10, 0.22, -90, 220, 1.5))
        case "sunny":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.26, box.height * 0.26, 8, 0.18, -90, 220, 1.3))
        case "fourSidedCookie":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.29, box.height * 0.29, 4, 0.16, 45, 180, 1.4))
        case "sixSidedCookie":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.29, box.height * 0.29, 6, 0.12, -90, 180, 1.3))
        case "sevenSidedCookie":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.29, box.height * 0.29, 7, 0.11, -90, 200, 1.2))
        case "nineSidedCookie":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.29, box.height * 0.29, 9, 0.09, -90, 220, 1.15))
        case "twelveSidedCookie":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.29, box.height * 0.29, 12, 0.07, -90, 240, 1.1))
        case "fourLeafClover":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.24, box.height * 0.24, 4, 0.34, 45, 180, 1.2))
        case "eightLeafClover":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.24, box.height * 0.24, 8, 0.22, -90, 220, 1.2))
        case "burst":
            return root.geometry.lineClosedPath(root.geometry.starPoints(cx, cy, 10, box.width * 0.33, box.height * 0.33, box.width * 0.17, box.height * 0.17, -90))
        case "softBurst":
            return root.geometry.smoothClosedPath(root.geometry.starPoints(cx, cy, 10, box.width * 0.31, box.height * 0.31, box.width * 0.22, box.height * 0.22, -90))
        case "boom":
            return root.geometry.lineClosedPath(root.geometry.starPoints(cx, cy, 16, box.width * 0.35, box.height * 0.35, box.width * 0.12, box.height * 0.12, -90))
        case "softBoom":
            return root.geometry.smoothClosedPath(root.geometry.starPoints(cx, cy, 16, box.width * 0.32, box.height * 0.32, box.width * 0.20, box.height * 0.20, -90))
        case "flower":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.23, box.height * 0.23, 8, 0.26, -90, 220, 1.0))
        case "puffy":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.25, box.height * 0.22, 9, 0.17, -90, 220, 1.0))
        case "puffyDiamond":
            return root.geometry.smoothClosedPath(root.geometry.wavePoints(cx, cy, box.width * 0.22, box.height * 0.22, 4, 0.26, 45, 180, 0.9))
        default:
            return ""
        }
    }
}
