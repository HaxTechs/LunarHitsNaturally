import QtQuick

QtObject {
    id: root

    readonly property real baseInsetRatio: 0.18
    readonly property real baseSquareRadiusRatio: 0.24
    readonly property real fullCornerRadiusRatio: 0.50
    readonly property real subtleCornerRadiusRatio: 0.14

    readonly property real archWidthRatio: 0.64
    readonly property real archHeightRatio: 0.80
    readonly property real archTopOffsetRatio: 0.10

    readonly property real semicircleWidthRatio: 0.68
    readonly property real semicircleHeightRatio: 0.58
    readonly property real semicircleTopOffsetRatio: 0.18

    readonly property real ovalWidthRatio: 0.72
    readonly property real ovalHeightRatio: 0.50
    readonly property real ovalRotation: -18

    readonly property real pillWidthRatio: 0.66
    readonly property real pillHeightRatio: 0.48
    readonly property real pillRotation: -32

    function widthFrom(box, ratio) {
        return box.width * ratio
    }

    function heightFrom(box, ratio) {
        return box.height * ratio
    }

    function centeredRect(box, widthRatio, heightRatio, topOffsetRatio) {
        const width = root.widthFrom(box, widthRatio)
        const height = root.heightFrom(box, heightRatio)
        const x = box.x + (box.width - width) / 2
        const y = box.y + box.height * (topOffsetRatio || 0)

        return Qt.rect(x, y, width, height)
    }

    function radiusFrom(rect, ratio) {
        return Math.min(rect.width, rect.height) * ratio
    }
}
