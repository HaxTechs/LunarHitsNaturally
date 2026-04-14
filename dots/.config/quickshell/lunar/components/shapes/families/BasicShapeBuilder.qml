import QtQuick

import "../core"

QtObject {
    id: root

    readonly property QtObject geometry: GeometryHelper {}
    readonly property QtObject tokens: ShapeTokens {}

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
            return root.archPath(box)
        case "semicircle":
            return root.semicirclePath(box)
        case "oval":
            return root.geometry.smoothClosedPath(
                root.geometry.ellipsePoints(
                    cx,
                    cy,
                    box.width * (root.tokens.ovalWidthRatio / 2),
                    box.height * (root.tokens.ovalHeightRatio / 2),
                    120,
                    root.tokens.ovalRotation
                )
            )
        case "pill":
            return root.geometry.smoothClosedPath(
                root.geometry.superellipsePoints(
                    cx,
                    cy,
                    box.width * (root.tokens.pillWidthRatio / 2),
                    box.height * (root.tokens.pillHeightRatio / 2),
                    7,
                    120,
                    root.tokens.pillRotation
                )
            )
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

    function archPath(box) {
        const rect = root.tokens.centeredRect(
            box,
            root.tokens.archWidthRatio,
            root.tokens.archHeightRatio,
            root.tokens.archTopOffsetRatio
        )
        const topRadius = root.tokens.radiusFrom(rect, root.tokens.fullCornerRadiusRatio)
        const bottomRadius = root.tokens.radiusFrom(rect, root.tokens.subtleCornerRadiusRatio)

        return root.geometry.roundedRectPathWithCorners(rect.x, rect.y, rect.width, rect.height, {
            topLeft: topRadius,
            topRight: topRadius,
            bottomRight: bottomRadius,
            bottomLeft: bottomRadius
        })
    }

    function semicirclePath(box) {
        const rect = root.tokens.centeredRect(
            box,
            root.tokens.semicircleWidthRatio,
            root.tokens.semicircleHeightRatio,
            root.tokens.semicircleTopOffsetRatio
        )
        const topRadius = root.tokens.radiusFrom(rect, root.tokens.fullCornerRadiusRatio)
        const bottomRadius = root.tokens.radiusFrom(rect, root.tokens.subtleCornerRadiusRatio)

        return root.geometry.roundedRectPathWithCorners(rect.x, rect.y, rect.width, rect.height, {
            topLeft: topRadius,
            topRight: topRadius,
            bottomRight: bottomRadius,
            bottomLeft: bottomRadius
        })
    }
}
