import QtQuick
import QtQuick.Shapes

import "../theme"

Item {
    id: root

    property string shapeKey: "slanted"
    property color fillColor: Theme.surface
    property color borderColor: Qt.alpha(Theme.primary, 0.78)
    property real borderWidth: 1.2
    property real surfaceOpacity: 1
    property real contentLeftPadding: 18
    property real contentRightPadding: 18
    property real contentTopPadding: 8
    property real contentBottomPadding: 8
    default property alias contentData: contentItem.data

    readonly property rect outerRect: Qt.rect(0, 0, width, height)
    readonly property rect innerRect: Qt.rect(
        root.borderWidth,
        root.borderWidth,
        Math.max(0, width - root.borderWidth * 2),
        Math.max(0, height - root.borderWidth * 2)
    )

    implicitWidth: Math.max(contentItem.implicitWidth + root.contentLeftPadding + root.contentRightPadding, 64)
    implicitHeight: Math.max(contentItem.implicitHeight + root.contentTopPadding + root.contentBottomPadding, 36)

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        asynchronous: true

        ShapePath {
            fillColor: root.borderColor
            strokeWidth: 0

            PathSvg {
                path: root.pathForRect(root.outerRect)
            }
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        asynchronous: true

        ShapePath {
            fillColor: Qt.alpha(root.fillColor, root.surfaceOpacity)
            strokeWidth: 0

            PathSvg {
                path: root.pathForRect(root.innerRect)
            }
        }
    }

    Item {
        id: contentItem
        anchors {
            fill: parent
            leftMargin: root.contentLeftPadding
            rightMargin: root.contentRightPadding
            topMargin: root.contentTopPadding
            bottomMargin: root.contentBottomPadding
        }
    }

    function formatNumber(value) {
        return Number(value.toFixed(2)).toString()
    }

    function pathForRect(rect) {
        switch (root.shapeKey) {
        case "pill":
            return root.roundedRectPath(rect.x, rect.y, rect.width, rect.height, rect.height / 2)
        case "arch":
            return root.roundedRectPathWithCorners(rect.x, rect.y, rect.width, rect.height, {
                topLeft: rect.height / 2,
                topRight: rect.height / 2,
                bottomRight: Math.min(rect.height * 0.18, 10),
                bottomLeft: Math.min(rect.height * 0.18, 10)
            })
        case "clamshell":
            return root.lineClosedPath([
                Qt.point(rect.x + root.capSize(rect, 0.44), rect.y),
                Qt.point(rect.x + rect.width - root.capSize(rect, 0.44), rect.y),
                Qt.point(rect.x + rect.width, rect.y + rect.height / 2),
                Qt.point(rect.x + rect.width - root.capSize(rect, 0.44), rect.y + rect.height),
                Qt.point(rect.x + root.capSize(rect, 0.44), rect.y + rect.height),
                Qt.point(rect.x, rect.y + rect.height / 2)
            ])
        case "fan":
            return root.fanPath(rect)
        case "slanted":
        default:
            return root.roundedPolygonPath([
                Qt.point(rect.x + root.capSize(rect, 0.72), rect.y),
                Qt.point(rect.x + rect.width, rect.y),
                Qt.point(rect.x + rect.width - root.capSize(rect, 0.72), rect.y + rect.height),
                Qt.point(rect.x, rect.y + rect.height)
            ], Math.min(rect.height * 0.24, 12))
        }
    }

    function capSize(rect, factor) {
        return Math.min(rect.width / 3, rect.height * factor)
    }

    function lineClosedPath(points) {
        if (!points.length)
            return ""

        const commands = [`M ${root.formatNumber(points[0].x)} ${root.formatNumber(points[0].y)}`]

        for (let index = 1; index < points.length; index++)
            commands.push(`L ${root.formatNumber(points[index].x)} ${root.formatNumber(points[index].y)}`)

        commands.push("Z")
        return commands.join(" ")
    }

    function roundedPolygonPath(points, radius) {
        if (!points.length)
            return ""

        const count = points.length
        const starts = []
        const ends = []

        for (let index = 0; index < count; index++) {
            const point = points[index]
            const prev = points[(index - 1 + count) % count]
            const next = points[(index + 1) % count]

            const toPrevX = prev.x - point.x
            const toPrevY = prev.y - point.y
            const toNextX = next.x - point.x
            const toNextY = next.y - point.y

            const prevLength = Math.hypot(toPrevX, toPrevY)
            const nextLength = Math.hypot(toNextX, toNextY)
            const localRadius = Math.min(radius, prevLength / 2, nextLength / 2)

            const prevUnitX = prevLength > 0 ? toPrevX / prevLength : 0
            const prevUnitY = prevLength > 0 ? toPrevY / prevLength : 0
            const nextUnitX = nextLength > 0 ? toNextX / nextLength : 0
            const nextUnitY = nextLength > 0 ? toNextY / nextLength : 0

            starts.push(Qt.point(
                point.x + prevUnitX * localRadius,
                point.y + prevUnitY * localRadius
            ))
            ends.push(Qt.point(
                point.x + nextUnitX * localRadius,
                point.y + nextUnitY * localRadius
            ))
        }

        const commands = [
            `M ${root.formatNumber(ends[count - 1].x)} ${root.formatNumber(ends[count - 1].y)}`
        ]

        for (let index = 0; index < count; index++) {
            commands.push(`L ${root.formatNumber(starts[index].x)} ${root.formatNumber(starts[index].y)}`)
            commands.push(`Q ${root.formatNumber(points[index].x)} ${root.formatNumber(points[index].y)} ${root.formatNumber(ends[index].x)} ${root.formatNumber(ends[index].y)}`)
        }

        commands.push("Z")
        return commands.join(" ")
    }

    function roundedRectPath(x, y, width, height, radius) {
        return root.roundedRectPathWithCorners(x, y, width, height, {
            topLeft: radius,
            topRight: radius,
            bottomRight: radius,
            bottomLeft: radius
        })
    }

    function roundedRectPathWithCorners(x, y, width, height, radii) {
        const topLeft = Math.min(radii.topLeft || 0, width / 2, height / 2)
        const topRight = Math.min(radii.topRight || 0, width / 2, height / 2)
        const bottomRight = Math.min(radii.bottomRight || 0, width / 2, height / 2)
        const bottomLeft = Math.min(radii.bottomLeft || 0, width / 2, height / 2)

        return [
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
        ].join(" ")
    }

    function fanPath(rect) {
        const cap = root.capSize(rect, 0.56)
        const shoulderHeight = rect.height * 0.38

        return [
            `M ${root.formatNumber(rect.x)} ${root.formatNumber(rect.y + rect.height)}`,
            `L ${root.formatNumber(rect.x)} ${root.formatNumber(rect.y + shoulderHeight)}`,
            `Q ${root.formatNumber(rect.x)} ${root.formatNumber(rect.y)} ${root.formatNumber(rect.x + cap)} ${root.formatNumber(rect.y)}`,
            `L ${root.formatNumber(rect.x + rect.width - cap)} ${root.formatNumber(rect.y)}`,
            `Q ${root.formatNumber(rect.x + rect.width)} ${root.formatNumber(rect.y)} ${root.formatNumber(rect.x + rect.width)} ${root.formatNumber(rect.y + shoulderHeight)}`,
            `L ${root.formatNumber(rect.x + rect.width)} ${root.formatNumber(rect.y + rect.height)}`,
            "Z"
        ].join(" ")
    }
}
