import QtQuick

import "../core"

QtObject {
    id: root

    readonly property GeometryHelper geometry: GeometryHelper {}

    function canHandle(shapeKey) {
        return [
            "pixelCircle",
            "pixelTriangle"
        ].includes(shapeKey)
    }

    function buildPath(box, shapeKey) {
        switch (shapeKey) {
        case "pixelCircle":
            return root.pixelCirclePath(box)
        case "pixelTriangle":
            return root.pixelTrianglePath(box)
        default:
            return ""
        }
    }

    function pixelCirclePath(box) {
        const grid = 12
        const cell = Math.floor(Math.min(box.width, box.height) / grid)
        const size = cell * grid
        const startX = box.x + (box.width - size) / 2
        const startY = box.y + (box.height - size) / 2
        const radius = grid / 2 - 0.55
        const center = (grid - 1) / 2
        const parts = []

        for (let row = 0; row < grid; row++) {
            for (let column = 0; column < grid; column++) {
                const dx = column - center
                const dy = row - center

                if (Math.sqrt(dx * dx + dy * dy) <= radius) {
                    parts.push(root.geometry.rectPath(
                        startX + column * cell,
                        startY + row * cell,
                        cell,
                        cell
                    ))
                }
            }
        }

        return root.geometry.combinePaths(parts)
    }

    function pixelTrianglePath(box) {
        const grid = 12
        const cell = Math.floor(Math.min(box.width, box.height) / grid)
        const width = cell * grid
        const height = cell * grid
        const startX = box.x + (box.width - width) / 2
        const startY = box.y + (box.height - height) / 2
        const parts = []

        for (let row = 0; row < grid; row++) {
            const normalizedY = row / (grid - 1)
            const fillColumns = Math.ceil((normalizedY + 0.05) * (grid * 0.9))
            const offset = Math.floor((grid - fillColumns) / 2)

            for (let column = offset; column < offset + fillColumns; column++) {
                parts.push(root.geometry.rectPath(
                    startX + column * cell,
                    startY + row * cell,
                    cell,
                    cell
                ))
            }
        }

        return root.geometry.combinePaths(parts)
    }
}
