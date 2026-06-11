pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects

// ─────────────────────────────────────────────────────────────────────────────
// LiquidBody
//
// The raw liquid morph effect — two rectangles merged by a blur+threshold
// shader pipeline. Handles geometry only, no content, no window management.
//
// Caller sets:
//   - anchorX/Y/W/H  → where the liquid is "attached" (bar stub)
//   - bodyX/Y/W/H/R  → the morphing panel body
//   - liquidColor     → both shapes must be same colour for merge to work
//   - progress        → 0 = collapsed, 1 = expanded
// ─────────────────────────────────────────────────────────────────────────────

Item {
    id: root

    // ── Geometry inputs ───────────────────────────────────────────────────────
    property real anchorX:      0
    property real anchorY:      0
    property real anchorWidth:  0
    property real anchorHeight: 0
    property real anchorRadius: 0

    property real bodyX:      0
    property real bodyY:      0
    property real bodyWidth:  0
    property real bodyHeight: 0
    property real bodyRadius: 0

    // ── Visual tuning ─────────────────────────────────────────────────────────
    property color liquidColor:  "#23252f"
    property real  blurRadius:   81.9    // higher = fatter goo neck
    property real  threshold:     0.18   // lower  = more goo survives
    property real  edgeSoftness:  0.05
    property real  colorBoost:    0.35   // pumps alpha field for thicker neck

    // ── Shader path ───────────────────────────────────────────────────────────
    property url shaderUrl: Qt.resolvedUrl("../../shaders/liquid.frag.qsb")

    // ── Stage 1: Source shapes ────────────────────────────────────────────────
    Item {
        id: sourceContainer
        anchors.fill: parent
        visible: false
        layer.enabled: true
        layer.smooth: true

        // Bar anchor stub — same colour as body so smin merges them
        Rectangle {
            x:      root.anchorX
            y:      root.anchorY
            width:  root.anchorWidth
            height: root.anchorHeight
            radius: root.anchorRadius
            color:  root.liquidColor
        }

        // Morphing body
        Rectangle {
            x:      root.bodyX
            y:      root.bodyY
            width:  root.bodyWidth
            height: root.bodyHeight
            radius: root.bodyRadius
            color:  root.liquidColor
        }
    }

    // ── Stage 2: Separable Gaussian blur (Qt MultiEffect — fast on GPU) ───────
    MultiEffect {
        id: blurred
        anchors.fill: parent
        source: sourceContainer
        visible: false
        layer.enabled: true
        layer.smooth: true

        blurEnabled:     true
        blur:            1.0
        blurMax:         root.blurRadius
        blurMultiplier:  0.0
    }

    // ── Stage 3: Alpha threshold → organic liquid surface ─────────────────────
    ShaderEffect {
        anchors.fill: parent

        property variant source:       blurred
        property real    threshold:    root.threshold
        property real    edgeSoftness: root.edgeSoftness
        property real    colorBoost:   root.colorBoost

        fragmentShader: root.shaderUrl
    }
}
