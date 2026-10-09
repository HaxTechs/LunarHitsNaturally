pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

import "../config"

// Advanced Display Brightness Controller supporting both internal laptop backlights
// (via brightnessctl) and external hardware monitors (via DDC/CI / ddcutil).
Singleton {
    id: root

    property bool available: false
    property bool ready: false
    property real value: 0.5
    property real pendingValue: value
    property bool needsWrite: false
    property bool syncAllMonitors: true
    property string targetMonitor: "all"
    property var monitors: []
    property bool hasBacklight: false

    readonly property string scriptPath: `${Paths.hyprRoot}/scripts/brightness-control.sh`

    function clamp(val) {
        return Math.max(0.01, Math.min(1.0, val))
    }

    function refresh() {
        if (!detectProcess.running) {
            detectProcess.running = true
        }
    }

    function setBrightness(val, target) {
        if (!root.available && root.ready)
            return

        root.value = root.clamp(val)
        root.pendingValue = root.value
        if (target !== undefined && target !== null && target !== "") {
            root.targetMonitor = target
        } else {
            root.targetMonitor = root.syncAllMonitors ? "all" : (Hyprland.focusedMonitor?.name || "all")
        }

        // Update local monitor representation in root.monitors array
        let updated = []
        for (let i = 0; i < root.monitors.length; i++) {
            let m = Object.assign({}, root.monitors[i])
            if (root.targetMonitor === "all" || root.targetMonitor === m.name) {
                m.brightness = Math.round(root.pendingValue * 100)
            }
            updated.push(m)
        }
        root.monitors = updated

        if (!writeProcess.running) {
            dispatchWrite()
        } else {
            root.needsWrite = true
        }
    }

    function setMonitorBrightness(monitorName, val) {
        setBrightness(val, monitorName)
    }

    function dispatchWrite() {
        root.needsWrite = false
        const pct = Math.round(root.pendingValue * 100)
        writeProcess.command = [root.scriptPath, "set", `${pct}`, root.targetMonitor]
        writeProcess.running = true
    }

    Component.onCompleted: root.refresh()

    Process {
        id: detectProcess
        command: [root.scriptPath, "detect"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text.trim())
                    root.available = !!data.available
                    root.hasBacklight = !!data.has_backlight
                    root.monitors = data.monitors || []
                    if (data.primary_brightness !== undefined) {
                        root.value = root.clamp(data.primary_brightness / 100.0)
                        root.pendingValue = root.value
                    }
                    root.ready = true
                } catch (e) {
                    console.warn("Failed to parse brightness detect output:", e)
                    root.ready = true
                }
            }
        }
    }

    Process {
        id: writeProcess

        onExited: {
            if (root.needsWrite) {
                root.dispatchWrite()
            }
        }
    }
}
