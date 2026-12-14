pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "."
import "../config"

Singleton {
    id: root

    readonly property var vizOptions: ConfigStore.options.visualizer
    readonly property int barCount: Math.max(12, Math.min(48, Number(vizOptions.barCount ?? 28)))
    readonly property int fps: Math.max(15, Math.min(90, Number(vizOptions.fps ?? 45)))
    readonly property int sensitivity: Math.max(30, Math.min(300, Number(vizOptions.sensitivity ?? 115)))
    readonly property bool onlyWhenPlaying: vizOptions.onlyWhenPlaying ?? true

    readonly property string fftBinaryPath: Quickshell.shellPath("scripts/lunar-fft")

    // Demand counters so Settings preview or popups can cleanly wake capture when active
    property int previewDemandCount: 0
    property bool previewSimulated: false

    readonly property bool barWantsViz: vizOptions.barEnabled ?? true
    readonly property bool mediaPillWantsViz: (vizOptions.barMediaEnabled ?? true)
        && MediaState.hasPlayer
        && ((vizOptions.coverHaloEnabled ?? true) || (vizOptions.barMediaCavaEnabled ?? true))
    readonly property bool playerWantsViz: (vizOptions.playerEnabled ?? true) && PopupState.activeShape === "music"

    readonly property bool anySurfaceVisible: root.barWantsViz
        || root.mediaPillWantsViz
        || root.playerWantsViz
        || root.previewDemandCount > 0

    readonly property bool captureWanted: root.anySurfaceVisible
        && (!root.onlyWhenPlaying || MediaState.isPlaying || root.previewDemandCount > 0)

    readonly property bool playbackActive: MediaState.isPlaying || !root.onlyWhenPlaying || root.previewDemandCount > 0

    property var values: root.makeZeroArray(root.barCount)
    property real peak: 0
    property real bass: 0
    property int frameTick: 0

    function makeZeroArray(count) {
        const arr = new Array(count)
        for (let i = 0; i < count; i++)
            arr[i] = 0
        return arr
    }

    function acquirePreview() {
        previewDemandCount += 1
    }

    function releasePreview() {
        previewDemandCount = Math.max(0, previewDemandCount - 1)
    }

    function restartCapture() {
        if (!fftProcess.running)
            return
        fftProcess.running = false
        restartTimer.restart()
    }

    onBarCountChanged: {
        root.values = root.makeZeroArray(root.barCount)
        root.restartCapture()
    }
    onFpsChanged: root.restartCapture()
    onSensitivityChanged: root.restartCapture()

    Connections {
        target: AudioState
        function onSinkChanged() {
            if (fftProcess.running)
                root.restartCapture()
        }
    }

    Timer {
        id: restartTimer
        interval: 80
        repeat: false
        onTriggered: {
            if (root.captureWanted)
                fftProcess.running = true
        }
    }

    onCaptureWantedChanged: {
        if (!root.captureWanted)
            decayTimer.start()
        else
            decayTimer.stop()
    }

    // Smoothly return bars to rest once paused or deactivated, then stop timer at 0% CPU
    Timer {
        id: decayTimer
        interval: 33
        repeat: true
        running: false
        onTriggered: {
            const cur = root.values
            const next = new Array(cur.length)
            let anyNonZero = false
            let maxV = 0
            let bassSum = 0
            const bassBands = Math.max(2, Math.floor(cur.length * 0.2))

            for (let i = 0; i < cur.length; i++) {
                let v = cur[i] * 0.72
                if (v < 0.008) v = 0
                else anyNonZero = true
                next[i] = v
                if (v > maxV) maxV = v
                if (i < bassBands) bassSum += v
            }

            root.values = next
            root.peak = maxV
            root.bass = bassSum / bassBands
            root.frameTick = (root.frameTick + 1) % 100000

            if (!anyNonZero)
                decayTimer.stop()
        }
    }

    Process {
        id: fftProcess
        running: root.captureWanted && !restartTimer.running
        command: [
            root.fftBinaryPath,
            String(root.barCount),
            String(root.fps),
            String(root.sensitivity)
        ]

        stdout: SplitParser {
            onRead: data => {
                const line = data.trim()
                if (!line)
                    return

                const parts = line.split(";")
                const n = root.barCount
                const next = new Array(n)
                let maxV = 0
                let bassSum = 0
                const bassBands = Math.max(2, Math.floor(n * 0.2))

                for (let i = 0; i < n; i++) {
                    const raw = i < parts.length ? parseInt(parts[i], 10) : 0
                    const norm = isNaN(raw) ? 0 : Math.max(0, Math.min(1, raw / 1000.0))
                    next[i] = norm
                    if (norm > maxV) maxV = norm
                    if (i < bassBands) bassSum += norm
                }

                root.values = next
                root.peak = maxV
                root.bass = bassSum / bassBands
                root.frameTick = (root.frameTick + 1) % 100000
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 && root.captureWanted) {
                console.warn("[VisualizerState] lunar-fft exited with", exitCode, exitStatus)
            }
        }
    }
}
