import QtQuick

QtObject {
    id: root

    function deg2rad(deg) {
        return deg * Math.PI / 180
    }

    function rotatePoint(point, cx, cy, angleRad) {
        const dx = point.x - cx
        const dy = point.y - cy

        return Qt.point(
            cx + dx * Math.cos(angleRad) - dy * Math.sin(angleRad),
            cy + dx * Math.sin(angleRad) + dy * Math.cos(angleRad)
        )
    }

    function midpoint(a, b) {
        return Qt.point((a.x + b.x) / 2, (a.y + b.y) / 2)
    }

    function boxPoint(box, x, y) {
        return Qt.point(box.x + box.width * x, box.y + box.height * y)
    }

    function boxPoints(box, pairs) {
        return pairs.map(pair => root.boxPoint(box, pair[0], pair[1]))
    }

    function ellipsePoints(cx, cy, rx, ry, samples, rotationDeg) {
        const points = []
        const rotation = root.deg2rad(rotationDeg || 0)

        for (let index = 0; index < samples; index++) {
            const angle = (Math.PI * 2 * index) / samples
            points.push(root.rotatePoint(
                Qt.point(
                    cx + Math.cos(angle) * rx,
                    cy + Math.sin(angle) * ry
                ),
                cx,
                cy,
                rotation
            ))
        }

        return points
    }

    function superellipsePoints(cx, cy, rx, ry, exponent, samples, rotationDeg) {
        const points = []
        const rotation = root.deg2rad(rotationDeg || 0)

        for (let index = 0; index < samples; index++) {
            const angle = (Math.PI * 2 * index) / samples
            const cosine = Math.cos(angle)
            const sine = Math.sin(angle)
            const x = Math.sign(cosine) * Math.pow(Math.abs(cosine), 2 / exponent)
            const y = Math.sign(sine) * Math.pow(Math.abs(sine), 2 / exponent)

            points.push(root.rotatePoint(
                Qt.point(cx + rx * x, cy + ry * y),
                cx,
                cy,
                rotation
            ))
        }

        return points
    }

    function polygonPoints(cx, cy, sides, rx, ry, rotationDeg, radiusScales) {
        const points = []
        const rotation = root.deg2rad(rotationDeg || 0)

        for (let index = 0; index < sides; index++) {
            const scale = radiusScales ? radiusScales[index % radiusScales.length] : 1
            const angle = rotation + (Math.PI * 2 * index) / sides
            points.push(Qt.point(
                cx + Math.cos(angle) * rx * scale,
                cy + Math.sin(angle) * ry * scale
            ))
        }

        return points
    }

    function starPoints(cx, cy, spikes, outerRx, outerRy, innerRx, innerRy, rotationDeg) {
        const points = []
        const rotation = root.deg2rad(rotationDeg || 0)

        for (let index = 0; index < spikes * 2; index++) {
            const outer = index % 2 === 0
            const radiusX = outer ? outerRx : innerRx
            const radiusY = outer ? outerRy : innerRy
            const angle = rotation + (Math.PI * index) / spikes

            points.push(Qt.point(
                cx + Math.cos(angle) * radiusX,
                cy + Math.sin(angle) * radiusY
            ))
        }

        return points
    }

    function wavePoints(cx, cy, rx, ry, lobes, amplitude, rotationDeg, samples, power) {
        const points = []
        const rotation = root.deg2rad(rotationDeg || 0)
        const steps = samples || 180
        const exponent = power || 1

        for (let index = 0; index < steps; index++) {
            const angle = (Math.PI * 2 * index) / steps
            let wave = Math.cos(lobes * angle)
            wave = Math.sign(wave) * Math.pow(Math.abs(wave), exponent)

            const scale = 1 + amplitude * wave
            points.push(root.rotatePoint(
                Qt.point(
                    cx + Math.cos(angle) * rx * scale,
                    cy + Math.sin(angle) * ry * scale
                ),
                cx,
                cy,
                rotation
            ))
        }

        return points
    }

    function skewPoints(points, anchorX, anchorY, skewXDeg, skewYDeg) {
        const skewXFactor = Math.tan(root.deg2rad(skewXDeg || 0))
        const skewYFactor = Math.tan(root.deg2rad(skewYDeg || 0))

        return points.map(point => {
            const dx = point.x - anchorX
            const dy = point.y - anchorY

            return Qt.point(
                anchorX + dx + skewXFactor * dy,
                anchorY + dy + skewYFactor * dx
            )
        })
    }

    function formatNumber(value) {
        return Number(value.toFixed(2)).toString()
    }

    function moveCommand(point) {
        return `M ${root.formatNumber(point.x)} ${root.formatNumber(point.y)}`
    }

    function lineCommand(point) {
        return `L ${root.formatNumber(point.x)} ${root.formatNumber(point.y)}`
    }

    function quadraticCommand(control, endPoint) {
        return `Q ${root.formatNumber(control.x)} ${root.formatNumber(control.y)} ${root.formatNumber(endPoint.x)} ${root.formatNumber(endPoint.y)}`
    }

    function cubicCommand(controlA, controlB, endPoint) {
        return `C ${root.formatNumber(controlA.x)} ${root.formatNumber(controlA.y)} ${root.formatNumber(controlB.x)} ${root.formatNumber(controlB.y)} ${root.formatNumber(endPoint.x)} ${root.formatNumber(endPoint.y)}`
    }

    function lineClosedPath(points) {
        if (!points.length)
            return ""

        const commands = [root.moveCommand(points[0])]

        for (let index = 1; index < points.length; index++)
            commands.push(root.lineCommand(points[index]))

        commands.push("Z")
        return commands.join(" ")
    }

    function smoothClosedPath(points) {
        if (!points.length)
            return ""

        const commands = []
        const start = root.midpoint(points[points.length - 1], points[0])

        commands.push(root.moveCommand(start))

        for (let index = 0; index < points.length; index++) {
            const next = root.midpoint(points[index], points[(index + 1) % points.length])
            commands.push(root.quadraticCommand(points[index], next))
        }

        commands.push("Z")
        return commands.join(" ")
    }

    function roundedRectPath(x, y, width, height, radius) {
        const clampedRadius = Math.min(radius, width / 2, height / 2)
        return root.roundedRectPathWithCorners(x, y, width, height, {
            topLeft: clampedRadius,
            topRight: clampedRadius,
            bottomRight: clampedRadius,
            bottomLeft: clampedRadius
        })
    }

    function roundedRectPathWithCorners(x, y, width, height, radii) {
        const topLeft = Math.min(radii.topLeft || 0, width / 2, height / 2)
        const topRight = Math.min(radii.topRight || 0, width / 2, height / 2)
        const bottomRight = Math.min(radii.bottomRight || 0, width / 2, height / 2)
        const bottomLeft = Math.min(radii.bottomLeft || 0, width / 2, height / 2)
        const commands = [
            `M ${root.formatNumber(x + topLeft)} ${root.formatNumber(y)}`,
            `L ${root.formatNumber(x + width - topRight)} ${root.formatNumber(y)}`,
            `Q ${root.formatNumber(x + width)} ${root.formatNumber(y)} ${root.formatNumber(x + width)} ${root.formatNumber(y + topRight)}`,
            `L ${root.formatNumber(x + width)} ${root.formatNumber(y + height - bottomRight)}`,
            `Q ${root.formatNumber(x + width)} ${root.formatNumber(y + height)} ${root.formatNumber(x + width - bottomRight)} ${root.formatNumber(y + height)}`,
            `L ${root.formatNumber(x + bottomLeft)} ${root.formatNumber(y + height)}`,
            `Q ${root.formatNumber(x)} ${root.formatNumber(y + height)} ${root.formatNumber(x)} ${root.formatNumber(y + height - bottomLeft)}`,
            `L ${root.formatNumber(x)} ${root.formatNumber(y + topLeft)}`,
            `Q ${root.formatNumber(x)} ${root.formatNumber(y)} ${root.formatNumber(x + topLeft)} ${root.formatNumber(y)}`,
            "Z"
        ]

        return commands.join(" ")
    }

    function roundedRectPathWithVerticalRadii(x, y, width, height, topRadius, bottomRadius) {
        return root.roundedRectPathWithCorners(x, y, width, height, {
            topLeft: topRadius,
            topRight: topRadius,
            bottomRight: bottomRadius,
            bottomLeft: bottomRadius
        })
    }

    function combinePaths(paths) {
        return paths.filter(path => path && path.length > 0).join(" ")
    }

    function rectPath(x, y, width, height) {
        return [
            `M ${root.formatNumber(x)} ${root.formatNumber(y)}`,
            `L ${root.formatNumber(x + width)} ${root.formatNumber(y)}`,
            `L ${root.formatNumber(x + width)} ${root.formatNumber(y + height)}`,
            `L ${root.formatNumber(x)} ${root.formatNumber(y + height)}`,
            "Z"
        ].join(" ")
    }
}
