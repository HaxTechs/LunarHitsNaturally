pragma ComponentBehavior: Bound

import QtQuick
import "../../"
import "../../theme"

Item {
    id: root

    property string styleKey: "catmull_rom"
    property color primaryColor: Theme.primary
    property color secondaryColor: Theme.tertiary
    property real opacityScale: 0.28
    property real innerRadius: 0.0
    property var customValues: null
    property int customCount: -1
    property bool active: true

    readonly property var sourceValues: root.customValues !== null ? root.customValues : VisualizerState.values
    readonly property int bandCount: Math.max(2, Math.min(48, root.customCount > 0 ? root.customCount : (root.sourceValues ? root.sourceValues.length : 28)))

    readonly property int shaderMode: {
        switch (root.styleKey) {
        case "catmull_rom":
        case "wave_particles":
            return 0
        case "smooth":
            return 1
        case "aurora_ribbon":
            return 2
        case "mirror_wave":
            return 3
        case "circular":
            return 4
        case "radial_spokes":
            return 5
        case "mesh":
            return 6
        default:
            return -1
        }
    }

    readonly property bool usesShader: root.shaderMode >= 0
    readonly property bool usesBarsOrDots: root.styleKey === "bars"
        || root.styleKey === "mirrored_bars"
        || root.styleKey === "jumping_bars"
        || root.styleKey === "dots"
    readonly property bool usesWaterfall: root.styleKey === "waterfall"
    readonly property bool usesParticles: root.styleKey === "particles" || root.styleKey === "wave_particles"

    readonly property bool hasEnergy: {
        if (!root.visible || !root.active)
            return false
        if (root.customValues !== null)
            return true
        return VisualizerState.captureWanted || VisualizerState.peak > 0.005
    }

    property real shaderTime: 0

    function bandAt(i) {
        const arr = root.sourceValues
        if (!arr || i < 0 || i >= arr.length)
            return 0.0
        const v = Number(arr[i])
        return isNaN(v) ? 0.0 : Math.max(0.0, Math.min(1.0, v))
    }

    function pack4(offset) {
        return Qt.vector4d(
            root.bandAt(offset),
            root.bandAt(offset + 1),
            root.bandAt(offset + 2),
            root.bandAt(offset + 3)
        )
    }

    // Only tick phase/physics when visible AND actively rendering time-based visualizers
    readonly property bool needsTick: root.visible && root.active && (
        (root.styleKey === "aurora_ribbon" || root.styleKey === "circular" || root.styleKey === "radial_spokes" || root.usesParticles || root.styleKey === "jumping_bars")
        && (root.hasEnergy || root.styleKey === "jumping_bars")
    )

    Timer {
        id: animTimer
        interval: 33
        repeat: true
        running: root.needsTick
        onTriggered: {
            root.shaderTime = (root.shaderTime + 0.033) % 3600
            if (root.styleKey === "jumping_bars")
                root.stepJumpingPeaks()
            if (root.usesParticles)
                root.stepParticles()
        }
    }

    // ─── 1. GPU Fragment Shader Surface (Catmull-Rom, Smooth, Aurora, Mirror, Circular, Radial, Mesh) ───
    ShaderEffect {
        id: shaderLayer
        anchors.fill: parent
        visible: root.usesShader && width > 1 && height > 1

        readonly property color uColor: root.primaryColor
        readonly property color uSecondaryColor: root.secondaryColor
        readonly property vector4d uParams: Qt.vector4d(
            root.shaderMode,
            root.bandCount,
            root.shaderTime,
            root.opacityScale
        )
        readonly property vector4d uGeom: Qt.vector4d(
            Math.max(1, width),
            Math.max(1, height),
            root.innerRadius,
            0
        )
        readonly property vector4d b0: root.pack4(0)
        readonly property vector4d b1: root.pack4(4)
        readonly property vector4d b2: root.pack4(8)
        readonly property vector4d b3: root.pack4(12)
        readonly property vector4d b4: root.pack4(16)
        readonly property vector4d b5: root.pack4(20)
        readonly property vector4d b6: root.pack4(24)
        readonly property vector4d b7: root.pack4(28)
        readonly property vector4d b8: root.pack4(32)
        readonly property vector4d b9: root.pack4(36)
        readonly property vector4d b10: root.pack4(40)
        readonly property vector4d b11: root.pack4(44)

        fragmentShader: Qt.resolvedUrl("shaders/wave_visualizer.frag.qsb")
    }

    // ─── 2. Pre-Allocated Bars / Mirrored Pills / Jumping Bars / Dots ──────────
    property var jumpingPeaks: {
        const arr = []
        for (let i = 0; i < 48; i++) arr.push(0)
        return arr
    }
    property var jumpingVels: {
        const arr = []
        for (let i = 0; i < 48; i++) arr.push(0)
        return arr
    }

    function stepJumpingPeaks() {
        const peaks = root.jumpingPeaks
        const vels = root.jumpingVels
        let changed = false
        for (let i = 0; i < root.bandCount; i++) {
            const target = root.bandAt(i)
            if (target > peaks[i]) {
                peaks[i] = target
                vels[i] = Math.max(0.08, (target - peaks[i]) * 2.5)
                changed = true
            } else if (peaks[i] > 0.004) {
                vels[i] = (vels[i] || 0) - 0.065
                peaks[i] = Math.max(0, peaks[i] + vels[i] * 0.16)
                changed = true
            }
        }
        if (changed) {
            root.jumpingPeaks = peaks.slice(0)
        }
    }

    Item {
        id: barsLayer
        anchors.fill: parent
        visible: root.usesBarsOrDots && width > 4 && height > 4
        opacity: root.opacityScale

        readonly property real spacing: Math.max(2, Math.min(5, width / (root.bandCount * 4.5)))
        readonly property real barWidth: Math.max(2, (width - spacing * Math.max(1, root.bandCount - 1)) / root.bandCount)

        Repeater {
            model: root.usesBarsOrDots ? root.bandCount : 0

            delegate: Item {
                id: bandItem
                required property int index
                readonly property real amp: root.bandAt(index)
                readonly property real peakAmp: root.jumpingPeaks[index] || 0

                x: index * (barsLayer.barWidth + barsLayer.spacing)
                y: 0
                width: barsLayer.barWidth
                height: barsLayer.height

                // Classic Bars + Jumping Bars body
                Rectangle {
                    visible: root.styleKey === "bars" || root.styleKey === "jumping_bars"
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(2, parent.height * bandItem.amp * 0.92)
                    radius: Math.min(width / 2, 4)
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: root.secondaryColor }
                        GradientStop { position: 1.0; color: Qt.alpha(root.primaryColor, 0.45) }
                    }
                }

                // Jumping Peak Cap
                Rectangle {
                    visible: root.styleKey === "jumping_bars" && bandItem.peakAmp > 0.02
                    width: parent.width
                    height: Math.max(2, Math.min(4, parent.height * 0.08))
                    radius: height / 2
                    y: Math.max(0, parent.height - (parent.height * Math.max(bandItem.amp, bandItem.peakAmp) * 0.92) - height - 2)
                    color: root.secondaryColor
                }

                // Mirrored Pill EQ Bars
                Rectangle {
                    visible: root.styleKey === "mirrored_bars"
                    anchors.centerIn: parent
                    width: parent.width
                    height: Math.max(3, parent.height * Math.max(0.06, bandItem.amp * 0.92))
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: root.secondaryColor }
                        GradientStop { position: 0.5; color: root.primaryColor }
                        GradientStop { position: 1.0; color: root.secondaryColor }
                    }
                }

                // Floating Dots
                Rectangle {
                    visible: root.styleKey === "dots"
                    readonly property real dotSize: Math.max(3, Math.min(parent.width * 0.95, 4 + bandItem.amp * 5))
                    width: dotSize
                    height: dotSize
                    radius: dotSize / 2
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Math.max(1, (parent.height - dotSize) * (1.0 - bandItem.amp * 0.9))
                    color: bandItem.amp > 0.55 ? root.secondaryColor : root.primaryColor
                    opacity: 0.35 + bandItem.amp * 0.65
                }
            }
        }
    }

    // ─── 3. Cascading Waterfall History (6 cached bands, light on CPU) ────────
    property var historyRows: []

    Connections {
        target: root.customValues !== null ? null : VisualizerState
        enabled: root.usesWaterfall && root.visible && root.active
        function onFrameTickChanged() {
            root.pushWaterfallFrame()
        }
    }

    Timer {
        interval: 45
        repeat: true
        running: root.usesWaterfall && root.visible && root.active && root.customValues !== null
        onTriggered: root.pushWaterfallFrame()
    }

    function pushWaterfallFrame() {
        const snap = new Array(root.bandCount)
        for (let i = 0; i < root.bandCount; i++)
            snap[i] = root.bandAt(i)
        const next = [snap].concat(root.historyRows.slice(0, 5))
        root.historyRows = next
    }

    Item {
        id: waterfallLayer
        anchors.fill: parent
        visible: root.usesWaterfall && width > 4 && height > 4
        opacity: root.opacityScale

        Repeater {
            model: root.usesWaterfall ? Math.min(6, root.historyRows.length) : 0

            delegate: Item {
                id: rowItem
                required property int index
                readonly property var rowData: root.historyRows[index] || []
                readonly property real rowHeight: waterfallLayer.height / 6

                x: 0
                y: index * rowHeight
                width: waterfallLayer.width
                height: rowHeight
                opacity: 1.0 - (index / 6.0) * 0.85

                Row {
                    anchors.fill: parent
                    spacing: 2

                    Repeater {
                        model: root.usesWaterfall ? root.bandCount : 0

                        delegate: Item {
                            required property int index
                            readonly property real val: index < rowItem.rowData.length ? Number(rowItem.rowData[index]) : 0
                            width: Math.max(2, (waterfallLayer.width - (root.bandCount - 1) * 2) / root.bandCount)
                            height: rowItem.rowHeight

                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: Math.max(1, parent.height * val * 0.9)
                                radius: Math.min(2, width / 2)
                                color: rowItem.index === 0 ? root.secondaryColor : root.primaryColor
                            }
                        }
                    }
                }
            }
        }
    }

    // ─── 4. Pre-Allocated Particles Pool (24 items, zero allocation churn) ─────
    readonly property int particlePoolSize: 24
    property var particlesPool: {
        const list = []
        for (let i = 0; i < 24; i++) {
            list.push({
                x: (i + 0.5) / 24.0,
                y: 0.9,
                vy: 0,
                vx: 0,
                life: 0,
                size: 4
            })
        }
        return list
    }

    function stepParticles() {
        const pool = root.particlesPool
        const count = root.bandCount
        const crestMode = root.styleKey === "wave_particles"

        for (let i = 0; i < pool.length; i++) {
            const p = pool[i]
            if (p.life > 0) {
                p.x += p.vx
                p.y -= p.vy
                p.life -= 0.036
            }
            if (p.life <= 0) {
                const bandIdx = Math.floor((i * 1.618 % 1) * count)
                const amp = root.bandAt(bandIdx)
                if (amp > 0.24) {
                    p.x = (bandIdx + Math.random()) / Math.max(1, count)
                    p.y = crestMode ? Math.max(0.08, 1.0 - amp * 0.92) : (0.95 - Math.random() * 0.12)
                    p.vy = 0.012 + amp * 0.032
                    p.vx = (Math.random() - 0.5) * 0.008
                    p.size = 3 + amp * 5
                    p.life = 0.65 + Math.random() * 0.35
                }
            }
        }
        root.particlesPool = pool.slice(0)
    }

    Item {
        id: particlesLayer
        anchors.fill: parent
        visible: root.usesParticles && width > 4 && height > 4
        opacity: root.opacityScale

        Repeater {
            model: root.usesParticles ? root.particlePoolSize : 0

            delegate: Rectangle {
                required property int index
                readonly property var p: root.particlesPool[index]
                readonly property real sz: p ? p.size : 4

                visible: p && p.life > 0.02
                x: p ? (p.x * particlesLayer.width - sz / 2) : 0
                y: p ? (p.y * particlesLayer.height - sz / 2) : 0
                width: sz
                height: sz
                radius: sz / 2
                color: index % 2 === 0 ? root.secondaryColor : root.primaryColor
                opacity: p ? Math.max(0, Math.min(1, p.life)) : 0
            }
        }
    }
}
