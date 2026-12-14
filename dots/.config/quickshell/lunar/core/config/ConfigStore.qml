pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "../.."

Singleton {
    id: root

    readonly property alias options: configAdapter
    readonly property string filePath: Paths.lunarConfigFile
    property bool ready: false
    readonly property var materialShapeKeys: [
        "circle",
        "square",
        "slanted",
        "arch",
        "semicircle",
        "oval",
        "pill",
        "triangle",
        "arrow",
        "fan",
        "diamond",
        "clamshell",
        "pentagon",
        "gem",
        "verysunny",
        "sunny",
        "cookie4",
        "clover4",
        "clover8",
        "burst",
        "softburst",
        "boom",
        "softboom",
        "flower",
        "puffy",
        "puffydiamond",
        "ghostish",
        "pixelcircle",
        "pixeltriangle",
        "bun",
        "heart"
    ]

    readonly property var visualizerStyleKeys: [
        "catmull_rom",
        "smooth",
        "bars",
        "jumping_bars",
        "dots",
        "circular",
        "particles",
        "wave_particles",
        "waterfall",
        "mesh",
        "mirrored_bars",
        "aurora_ribbon",
        "radial_spokes",
        "mirror_wave"
    ]

    readonly property var visualizerStyleLabels: ({
        catmull_rom: "Catmull-Rom Wave",
        smooth: "Smooth Bezier",
        bars: "Classic Bars",
        jumping_bars: "Jumping Bars",
        dots: "Floating Dots",
        circular: "Circular Halo",
        particles: "Particles",
        wave_particles: "Wave + Particles",
        waterfall: "Waterfall History",
        mesh: "Matrix Mesh",
        mirrored_bars: "Mirrored Pills",
        aurora_ribbon: "Aurora Ribbon",
        radial_spokes: "Radial Spokes",
        mirror_wave: "Mirror Harmonic"
    })

    function clampInt(value, min, max) {
        return Math.max(min, Math.min(max, Math.round(Number(value))))
    }

    function setBarPosition(value) {
        if (!["top", "bottom", "left", "right"].includes(value))
            return

        configAdapter.bar.position = value
    }

    function setBarHorizontalMargin(value) {
        configAdapter.bar.horizontalMargin = clampInt(value, 0, 64)
    }

    function setBarVerticalMargin(value) {
        configAdapter.bar.verticalMargin = clampInt(value, 0, 64)
    }

    function setBarOpacity(value) {
        configAdapter.bar.opacity = clampInt(value, 35, 100)
    }

    function setBarRadius(value) {
        configAdapter.bar.radius = clampInt(value, 0, 48)
    }

    function setBarShape(value) {
        if (!["slanted", "clamshell", "arch", "fan", "pill"].includes(value))
            return

        configAdapter.bar.shape = value
    }

    function setBarTranslucent(value) {
        configAdapter.bar.translucent = !!value
    }

    function setBarAutoHide(value) {
        configAdapter.bar.autoHide = !!value
    }

    function toggleBarAutoHide() {
        configAdapter.bar.autoHide = !configAdapter.bar.autoHide
    }

    function setWorkspaceCount(value) {
        configAdapter.bar.workspaces.shown = clampInt(value, 1, 16)
    }

    function setWorkspaceEmptyShape(value) {
        if (!root.materialShapeKeys.includes(value))
            return

        configAdapter.bar.workspaces.emptyShape = value
    }

    function setWorkspaceOccupiedShape(value) {
        if (!root.materialShapeKeys.includes(value))
            return

        configAdapter.bar.workspaces.occupiedShape = value
    }

    function setWorkspaceActiveShape(value) {
        if (!root.materialShapeKeys.includes(value))
            return

        configAdapter.bar.workspaces.activeShape = value
    }

    function setWorkspaceNumberRevealDelay(value) {
        configAdapter.bar.workspaces.numberRevealDelay = clampInt(value, 0, 400)
    }

    function setBarShowScreenName(value) {
        configAdapter.bar.showScreenName = !!value
    }

    function setClockUse24Hour(value) {
        configAdapter.clock.use24Hour = !!value
    }

    function setClockShowSeconds(value) {
        configAdapter.clock.showSeconds = !!value
    }

    function setToggleIconsEnabled(value) {
        configAdapter.ui.toggleIcons = !!value
    }

    function setWosdEnabled(value) {
        configAdapter.ui.showWosd = !!value
    }

    function setCaffeineEnabled(value) {
        configAdapter.ui.caffeineEnabled = !!value
    }

    function setNightLightEnabled(value) {
        configAdapter.ui.nightLightEnabled = !!value
    }

    function setVisualizerBarEnabled(value) {
        configAdapter.visualizer.barEnabled = !!value
    }

    function setVisualizerBarStyle(value) {
        if (!root.visualizerStyleKeys.includes(value))
            return
        configAdapter.visualizer.barStyle = value
    }

    function setVisualizerBarOpacity(value) {
        configAdapter.visualizer.barOpacity = clampInt(value, 5, 80)
    }

    function setVisualizerBarMediaEnabled(value) {
        configAdapter.visualizer.barMediaEnabled = !!value
    }

    function setVisualizerCoverHaloEnabled(value) {
        configAdapter.visualizer.coverHaloEnabled = !!value
    }

    function setVisualizerBarMediaCavaEnabled(value) {
        configAdapter.visualizer.barMediaCavaEnabled = !!value
    }

    function setVisualizerPlayerEnabled(value) {
        configAdapter.visualizer.playerEnabled = !!value
    }

    function setVisualizerPlayerStyle(value) {
        if (!root.visualizerStyleKeys.includes(value))
            return
        configAdapter.visualizer.playerStyle = value
    }

    function setVisualizerPlayerOpacity(value) {
        configAdapter.visualizer.playerOpacity = clampInt(value, 5, 85)
    }

    function setVisualizerBarCount(value) {
        configAdapter.visualizer.barCount = clampInt(value, 12, 48)
    }

    function setVisualizerFps(value) {
        configAdapter.visualizer.fps = clampInt(value, 15, 90)
    }

    function setVisualizerSensitivity(value) {
        configAdapter.visualizer.sensitivity = clampInt(value, 30, 300)
    }

    function setVisualizerOnlyWhenPlaying(value) {
        configAdapter.visualizer.onlyWhenPlaying = !!value
    }

    function setVisualizerBarMediaMaxWidth(value) {
        configAdapter.visualizer.barMediaMaxWidth = clampInt(value, 130, 340)
    }

    function reload() {
        configFile.reload()
    }

    Timer {
        id: reloadTimer
        interval: 100
        repeat: false
        onTriggered: configFile.reload()
    }

    Timer {
        id: writeTimer
        interval: 100
        repeat: false
        onTriggered: configFile.writeAdapter()
    }

    FileView {
        id: configFile
        path: root.filePath
        watchChanges: true

        onFileChanged: reloadTimer.restart()
        onAdapterUpdated: writeTimer.restart()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            console.warn(`Config load failed for ${root.filePath}: ${error}`)
            if (error === FileViewError.FileNotFound) {
                writeTimer.restart()
            }
        }

        adapter: JsonAdapter {
            id: configAdapter

            property int version: 4

            property JsonObject bar: JsonObject {
                property string position: "top"
                property string shape: "slanted"
                property int horizontalMargin: 8
                property int verticalMargin: 6
                property int opacity: 72
                property int radius: 22
                property bool translucent: true
                property bool autoHide: false
                property bool showScreenName: true
                property JsonObject workspaces: JsonObject {
                    property int shown: 5
                    property string emptyShape: "arch"
                    property string occupiedShape: "fan"
                    property string activeShape: "pixelcircle"
                    property int numberRevealDelay: 90
                }
            }

            property JsonObject clock: JsonObject {
                property bool use24Hour: false
                property bool showSeconds: false
            }

            property JsonObject ui: JsonObject {
                property bool toggleIcons: true
                property bool showWosd: true
                property bool caffeineEnabled: false
                property bool nightLightEnabled: false
            }

            property JsonObject visualizer: JsonObject {
                property bool barEnabled: true
                property string barStyle: "catmull_rom"
                property int barOpacity: 22
                property bool barMediaEnabled: true
                property bool coverHaloEnabled: true
                property bool barMediaCavaEnabled: true
                property int barMediaMaxWidth: 220
                property bool playerEnabled: true
                property string playerStyle: "catmull_rom"
                property int playerOpacity: 28
                property int barCount: 28
                property int fps: 45
                property int sensitivity: 115
                property bool onlyWhenPlaying: true
            }
        }
    }
}
