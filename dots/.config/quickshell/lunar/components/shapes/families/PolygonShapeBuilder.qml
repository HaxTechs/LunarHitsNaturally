import QtQuick

import "../core"

QtObject {
    id: root

    readonly property GeometryHelper geometry: GeometryHelper {}

    function canHandle(shapeKey) {
        return [
            "diamond",
            "clamshell",
            "pentagon",
            "gem"
        ].includes(shapeKey)
    }

    function buildPath(box, shapeKey, cx, cy) {
        switch (shapeKey) {
        case "diamond":
            return root.geometry.smoothClosedPath(root.geometry.polygonPoints(cx, cy, 4, box.width * 0.26, box.height * 0.34, 45))
        case "clamshell":
            return root.geometry.smoothClosedPath(root.geometry.polygonPoints(cx, cy, 6, box.width * 0.37, box.height * 0.26, 0))
        case "pentagon":
            return root.geometry.smoothClosedPath(root.geometry.polygonPoints(cx, cy, 5, box.width * 0.31, box.height * 0.31, -90))
        case "gem":
            return root.geometry.smoothClosedPath(root.geometry.polygonPoints(cx, cy, 6, box.width * 0.31, box.height * 0.31, -90, [1.04, 0.94, 1.00, 1.05, 0.92, 0.98]))
        default:
            return ""
        }
    }
}
