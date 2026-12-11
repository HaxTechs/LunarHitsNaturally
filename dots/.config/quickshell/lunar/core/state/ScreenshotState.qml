pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property bool active: false
    property string activeFilePath: ""
    property int shotWidth: 0
    property int shotHeight: 0
    property string shotType: "smart" // "smart", "full", "window", "ocr"
    property string targetMonitorName: ""

    property bool ocrRunning: false
    property bool ocrDone: false
    property string ocrResultText: ""
    property bool copyDone: false
    property string statusMessage: "Screenshot Saved"
    property real progressFraction: 1.0

    readonly property string shotDimensionsText: {
        if (shotType === "active") {
            return shotWidth > 0 && shotHeight > 0 ? `${shotWidth} × ${shotHeight} (Active)` : "Active Screen"
        }
        if (shotType === "full") {
            return shotWidth > 0 && shotHeight > 0 ? `${shotWidth} × ${shotHeight} (All)` : "All Displays"
        }
        return shotWidth > 0 && shotHeight > 0 ? `${shotWidth} × ${shotHeight}` : "Snip"
    }

    readonly property int autoDismissDurationMs: 4500
    property int elapsedMs: 0
    property bool paused: false

    Timer {
        id: dismissCountdown
        interval: 50
        repeat: true
        running: root.active && !root.paused
        onTriggered: {
            root.elapsedMs += interval
            root.progressFraction = Math.max(0, 1.0 - (root.elapsedMs / root.autoDismissDurationMs))
            if (root.elapsedMs >= root.autoDismissDurationMs) {
                root.dismiss()
            }
        }
    }

    Timer {
        id: feedbackTimer
        interval: 2200
        repeat: false
        onTriggered: {
            root.copyDone = false
            root.statusMessage = "Screenshot Saved"
        }
    }

    function show(jsonPayload) {
        try {
            var data = typeof jsonPayload === "string" ? JSON.parse(jsonPayload) : jsonPayload
            root.activeFilePath = data.path || ""
            root.shotWidth = data.width || 0
            root.shotHeight = data.height || 0
            root.shotType = data.type || "smart"
            root.targetMonitorName = Hyprland.focusedMonitor?.name || ""

            root.ocrRunning = false
            root.ocrDone = false
            root.ocrResultText = ""
            root.copyDone = true
            root.statusMessage = "Screenshot Saved"
            root.elapsedMs = 0
            root.progressFraction = 1.0
            root.paused = false
            root.active = true
            feedbackTimer.restart()
        } catch (e) {
            console.error("[ScreenshotState] Error showing screenshot pill:", e)
        }
    }

    function showOcrToast(jsonPayload) {
        try {
            var data = typeof jsonPayload === "string" ? JSON.parse(jsonPayload) : jsonPayload
            var lines = data.lines || 1
            root.statusMessage = `Copied ${lines} line${lines === 1 ? '' : 's'} to clipboard`
            root.activeFilePath = ""
            root.shotWidth = 0
            root.shotHeight = 0
            root.shotType = "ocr"
            root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
            root.ocrRunning = false
            root.ocrDone = true
            root.copyDone = true
            root.elapsedMs = 0
            root.progressFraction = 1.0
            root.paused = false
            root.active = true
        } catch (e) {
            console.error("[ScreenshotState] Error showing OCR toast:", e)
        }
    }

    function dismiss() {
        root.active = false
        root.paused = false
        root.elapsedMs = 0
    }

    function pauseTimer() {
        root.paused = true
    }

    function resumeTimer() {
        root.paused = false
    }

    function copyToClipboard() {
        if (!root.activeFilePath) return
        copyBashProc.command = ["bash", "-c", `wl-copy -t image/png < "${root.activeFilePath}"`]
        copyBashProc.running = true
        root.copyDone = true
        root.statusMessage = "Copied to Clipboard!"
        feedbackTimer.restart()
    }

    function runOcr() {
        if (!root.activeFilePath || root.ocrRunning) return
        root.ocrRunning = true
        root.statusMessage = "Extracting Text..."
        ocrProc.command = ["bash", "-c", `tesseract "${root.activeFilePath}" stdout -l eng 2>/dev/null | wl-copy`]
        ocrProc.running = true
    }

    function editWithSatty() {
        if (!root.activeFilePath) return
        sattyProc.command = ["satty", "-f", root.activeFilePath, "--output-filename", root.activeFilePath, "--early-exit", "all"]
        sattyProc.running = true
        root.dismiss()
    }

    function openViewer() {
        if (!root.activeFilePath) return
        viewerProc.command = ["xdg-open", root.activeFilePath]
        viewerProc.running = true
        root.dismiss()
    }

    function openInFolder() {
        if (!root.activeFilePath) return
        folderProc.command = ["bash", "-c", `dolphin --select "${root.activeFilePath}" 2>/dev/null || xdg-open "$(dirname "${root.activeFilePath}")"`]
        folderProc.running = true
        root.dismiss()
    }

    function discard() {
        if (root.activeFilePath) {
            discardProc.command = ["rm", "-f", root.activeFilePath]
            discardProc.running = true
        }
        clearClipProc.command = ["wl-copy", "-c"]
        clearClipProc.running = true
        root.dismiss()
    }

    Process { id: copyBashProc }
    Process {
        id: ocrProc
        onExited: {
            root.ocrRunning = false
            root.ocrDone = true
            root.copyDone = true
            root.statusMessage = "OCR Text Copied!"
            feedbackTimer.restart()
        }
    }
    Process { id: sattyProc }
    Process { id: viewerProc }
    Process { id: folderProc }
    Process { id: discardProc }
    Process { id: clearClipProc }
}
