pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    property real anchorX: 0
    property real anchorY: 0
    property real anchorWidth: 0
    property real anchorHeight: 0
    property real anchorRadius: 0

    property real bodyX: 0
    property real bodyY: 0
    property real bodyWidth: 0
    property real bodyHeight: 0
    property real bodyRadius: 0

    property color liquidColor: "#23252f"
    property real progress: 0

    property real edgeSoftness: 0.85
    property real smoothK: 38.0
    property real neckStrength: 1.0
    property real pinchStrength: 0.72
    property real gravity: 7.0
    property real volumePreservation: 0.55
    property real breatheAmplitude: 0.45
    property real rimStrength: 0.55
    property real separationProgress: 0.82
    property real surfaceAlpha: 1.0
    property bool animateSurface: false

    property url shaderUrl: Qt.resolvedUrl("../../shaders/liquid.frag.qsb")

    property real _time: 0
    readonly property real _renderPadding: Math.max(18, root.smoothK * 1.9 + Math.abs(root.gravity) + root.breatheAmplitude + root.rimStrength * 8)
    readonly property real _minX: Math.max(0, Math.floor(Math.min(root.anchorX, root.bodyX) - root._renderPadding))
    readonly property real _minY: Math.max(0, Math.floor(Math.min(root.anchorY, root.bodyY) - root._renderPadding))
    readonly property real _maxX: Math.min(root.width, Math.ceil(Math.max(root.anchorX + root.anchorWidth, root.bodyX + root.bodyWidth) + root._renderPadding))
    readonly property real _maxY: Math.min(root.height, Math.ceil(Math.max(root.anchorY + root.anchorHeight, root.bodyY + root.bodyHeight) + root._renderPadding))
    readonly property real _renderWidth: Math.max(0, root._maxX - root._minX)
    readonly property real _renderHeight: Math.max(0, root._maxY - root._minY)

    NumberAnimation on _time {
        from: 0
        to: 4096
        duration: 4096000
        loops: Animation.Infinite
        running: root.visible && root.animateSurface && root.breatheAmplitude > 0
    }

    ShaderEffect {
        x: root._minX
        y: root._minY
        width: root._renderWidth
        height: root._renderHeight
        visible: width > 0 && height > 0 && root.surfaceAlpha > 0
        blending: true

        property vector2d itemSize: Qt.vector2d(width, height)
        property real progress: root.progress
        property real edgeSoftness: root.edgeSoftness
        property real smoothK: root.smoothK
        property real neckStrength: root.neckStrength
        property real pinchStrength: root.pinchStrength
        property real gravity: root.gravity
        property real volumePreservation: root.volumePreservation
        property real breatheAmplitude: root.breatheAmplitude
        property real rimStrength: root.rimStrength
        property real time: root._time
        property real separationProgress: root.separationProgress
        property real surfaceAlpha: root.surfaceAlpha
        property real reserved0: 0
        property real reserved1: 0
        property color fillColor: root.liquidColor
        property vector4d anchorRect: Qt.vector4d(root.anchorX - x, root.anchorY - y, root.anchorWidth, root.anchorHeight)
        property vector4d bodyRect: Qt.vector4d(root.bodyX - x, root.bodyY - y, root.bodyWidth, root.bodyHeight)
        property vector4d radii: Qt.vector4d(root.anchorRadius, root.bodyRadius, 0, 0)

        fragmentShader: root.shaderUrl
    }
}