import QtQuick

import "../core"

QtObject {
    id: root

    readonly property QtObject geometry: GeometryHelper {}

    function canHandle(shapeKey) {
        return [
            "circle",
            "square",
            "slanted",
            "arch",
            "semicircle",
            "oval",
            "pill",
            "triangle",
            "arrow",
            "fan"
        ].includes(shapeKey)
    }

    function buildPath(box, shapeKey, cx, cy) {
        switch (shapeKey) {
        case "circle":
            return root.geometry.smoothClosedPath(root.geometry.ellipsePoints(cx, cy, box.width * 0.34, box.height * 0.34, 120, 0))
        case "square":
            return root.geometry.smoothClosedPath(root.geometry.superellipsePoints(cx, cy, box.width * 0.34, box.height * 0.34, 5.5, 120, 0))
        case "slanted":
            return root.geometry.smoothClosedPath(root.geometry.skewPoints(
                root.geometry.superellipsePoints(cx, cy, box.width * 0.33, box.height * 0.33, 5.5, 120, 0),
                cx,
                cy,
                -10,
                0
            ))
        case "arch":
            return root.geometry.smoothClosedPath(root.geometry.boxPoints(box, [
                [0.18, 0.98],
                [0.18, 0.42],
                [0.28, 0.16],
                [0.50, 0.02],
                [0.72, 0.16],
                [0.82, 0.42],
                [0.82, 0.98]
            ]))
        case "semicircle":
            return root.semicirclePath(box)
        case "oval":
            return root.geometry.smoothClosedPath(root.geometry.ellipsePoints(cx, cy, box.width * 0.36, box.height * 0.25, 120, -28))
        case "pill":
            return root.geometry.smoothClosedPath(root.geometry.superellipsePoints(cx, cy, box.width * 0.33, box.height * 0.24, 7, 120, -36))
        case "triangle":
            return root.geometry.smoothClosedPath(root.geometry.polygonPoints(cx, cy, 3, box.width * 0.30, box.height * 0.29, -90))
        case "arrow":
            return root.geometry.smoothClosedPath(root.geometry.boxPoints(box, [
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
            ]))
        case "fan":
            return root.geometry.smoothClosedPath(root.geometry.boxPoints(box, [
                [0.18, 0.82],
                [0.18, 0.44],
                [0.32, 0.18],
                [0.72, 0.18],
                [0.86, 0.32],
                [0.86, 0.82]
            ]))
        default:
            return ""
        }
    }

    function semicirclePath(box) {
        const points = []
        const cx = box.x + box.width / 2
        const cy = box.y + box.height * 0.92
        const rx = box.width * 0.34
        const ry = box.height * 0.38

        for (let index = 0; index <= 80; index++) {
            const angle = Math.PI - (Math.PI * index) / 80
            points.push(Qt.point(
                cx + Math.cos(angle) * rx,
                cy - Math.sin(angle) * ry
            ))
        }

        points.push(Qt.point(cx + rx, cy))
        points.push(Qt.point(cx - rx, cy))

        return root.geometry.lineClosedPath(points)
    }
}
