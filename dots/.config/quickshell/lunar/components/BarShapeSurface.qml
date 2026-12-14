import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

import "../theme"

Item {
    id: root

    property string shapeKey: "slanted"
    property bool verticalMode: false
    property color fillColor: Theme.surface
    property color borderColor: Qt.alpha(Theme.primary, 0.78)
    property real borderWidth: 1.2
    property real surfaceOpacity: 1
    property real archTopRadius: Math.min(root.drawRect.height * 0.5, 22)
    property real archBottomRadius: Math.min(root.drawRect.height * 0.18, 8)
    property real fanSmallRadius: Math.min(12, root.drawRect.height * 0.34)
    property real fanLargeRadius: Math.min(root.drawRect.height * 0.5, root.drawRect.width * 0.5)
    property real pillRadius: Math.min(root.drawRect.height * 0.5, root.drawRect.width * 0.5)
    property real contentLeftPadding: 18
    property real contentRightPadding: 18
    property real contentTopPadding: 8
    property real contentBottomPadding: 8
    property Component backdropComponent: null
    property bool backdropActive: false
    default property alias contentData: contentItem.data

    readonly property rect drawRect: Qt.rect(
        root.borderWidth / 2,
        root.borderWidth / 2,
        Math.max(0, width - root.borderWidth),
        Math.max(0, height - root.borderWidth)
    )

    implicitWidth: Math.max(contentItem.implicitWidth + root.contentLeftPadding + root.contentRightPadding, 64)
    implicitHeight: Math.max(contentItem.implicitHeight + root.contentTopPadding + root.contentBottomPadding, 36)

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        asynchronous: true

        ShapePath {
            fillColor: Qt.alpha(root.fillColor, root.surfaceOpacity)
            strokeColor: root.borderColor
            strokeWidth: root.borderWidth
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: root.pathForRect(root.drawRect)
            }
        }
    }

    // Vector mask generated only when a full-bar backdrop visualizer is enabled
    Item {
        id: backdropMaskItem
        anchors.fill: parent
        visible: false
        layer.enabled: root.backdropActive

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            asynchronous: true

            ShapePath {
                fillColor: "#ffffff"
                strokeColor: "transparent"
                strokeWidth: 0

                PathSvg {
                    path: root.pathForRect(root.drawRect)
                }
            }
        }
    }

    Loader {
        id: backdropLoader
        anchors.fill: parent
        active: root.backdropActive && root.backdropComponent !== null
        sourceComponent: root.backdropComponent
        layer.enabled: active
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: backdropMaskItem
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
            return root.roundedRectPath(rect.x, rect.y, rect.width, rect.height, root.pillRadius)
        case "arch":
            return root.roundedRectPathWithCorners(rect.x, rect.y, rect.width, rect.height, {
                topLeft: root.archTopRadius,
                topRight: root.archTopRadius,
                bottomRight: root.archBottomRadius,
                bottomLeft: root.archBottomRadius
            })
        case "clamshell":
            return root.clamshellPath(rect)
        case "fan":
            return root.roundedRectPathWithCorners(rect.x, rect.y, rect.width, rect.height, {
                topLeft: root.fanSmallRadius,
                topRight: root.fanLargeRadius,
                bottomRight: root.fanSmallRadius,
                bottomLeft: root.fanSmallRadius
            })
        case "slanted":
        default:
            return root.roundedPolygonPath([
                Qt.point(rect.x + root.capSize(rect, 0.48), rect.y),
                Qt.point(rect.x + rect.width, rect.y),
                Qt.point(rect.x + rect.width - root.capSize(rect, 0.48), rect.y + rect.height),
                Qt.point(rect.x, rect.y + rect.height)
            ], Math.min(rect.height * 0.38, 13))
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

    function clamshellPath(rect) {
        if (root.verticalMode) {
            const tipInset = Math.min(rect.height * 0.2, Math.max(rect.width * 0.7, 22))
            const sideInset = Math.min(rect.width * 0.08, 4)

            return root.roundedPolygonPath([
                Qt.point(rect.x + rect.width / 2, rect.y),
                Qt.point(rect.x + rect.width - sideInset, rect.y + tipInset),
                Qt.point(rect.x + rect.width - sideInset, rect.y + rect.height - tipInset),
                Qt.point(rect.x + rect.width / 2, rect.y + rect.height),
                Qt.point(rect.x + sideInset, rect.y + rect.height - tipInset),
                Qt.point(rect.x + sideInset, rect.y + tipInset)
            ], Math.min(rect.width * 0.24, 7))
        }

        return root.roundedPolygonPath([
            Qt.point(rect.x + root.capSize(rect, 0.44), rect.y),
            Qt.point(rect.x + rect.width - root.capSize(rect, 0.44), rect.y),
            Qt.point(rect.x + rect.width, rect.y + rect.height / 2),
            Qt.point(rect.x + rect.width - root.capSize(rect, 0.44), rect.y + rect.height),
            Qt.point(rect.x + root.capSize(rect, 0.44), rect.y + rect.height),
            Qt.point(rect.x, rect.y + rect.height / 2)
        ], Math.min(rect.height * 0.26, 12))
    }
}
