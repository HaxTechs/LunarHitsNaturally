import QtQuick

import "../core"

QtObject {
    id: root

    readonly property GeometryHelper geometry: GeometryHelper {}

    function canHandle(shapeKey) {
        return [
            "ghostish",
            "bun",
            "heart"
        ].includes(shapeKey)
    }

    function buildPath(box, shapeKey) {
        switch (shapeKey) {
        case "ghostish":
            return root.geometry.smoothClosedPath(root.geometry.boxPoints(box, [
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
            ]))
        case "bun":
            return root.geometry.combinePaths([
                root.geometry.roundedRectPath(
                    box.x + box.width * 0.18,
                    box.y + box.height * 0.10,
                    box.width * 0.64,
                    box.height * 0.34,
                    box.height * 0.16
                ),
                root.geometry.roundedRectPath(
                    box.x + box.width * 0.18,
                    box.y + box.height * 0.56,
                    box.width * 0.64,
                    box.height * 0.34,
                    box.height * 0.16
                )
            ])
        case "heart":
            return root.heartPath(box)
        default:
            return ""
        }
    }

    function heartPath(box) {
        const x = box.x
        const y = box.y
        const width = box.width
        const height = box.height

        return [
            `M ${root.geometry.formatNumber(x + width * 0.5)} ${root.geometry.formatNumber(y + height * 0.92)}`,
            root.geometry.cubicCommand(
                Qt.point(x + width * 0.16, y + height * 0.60),
                Qt.point(x + width * 0.04, y + height * 0.28),
                Qt.point(x + width * 0.28, y + height * 0.16)
            ),
            root.geometry.cubicCommand(
                Qt.point(x + width * 0.42, y + height * 0.08),
                Qt.point(x + width * 0.48, y + height * 0.20),
                Qt.point(x + width * 0.50, y + height * 0.28)
            ),
            root.geometry.cubicCommand(
                Qt.point(x + width * 0.52, y + height * 0.20),
                Qt.point(x + width * 0.58, y + height * 0.08),
                Qt.point(x + width * 0.72, y + height * 0.16)
            ),
            root.geometry.cubicCommand(
                Qt.point(x + width * 0.96, y + height * 0.28),
                Qt.point(x + width * 0.84, y + height * 0.60),
                Qt.point(x + width * 0.50, y + height * 0.92)
            ),
            "Z"
        ].join(" ")
    }
}
