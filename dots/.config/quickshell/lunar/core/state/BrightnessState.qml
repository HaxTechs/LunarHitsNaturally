pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Lightweight brightnessctl backend. End-4 additionally supports DDC/CI;
// this deliberately targets Lunar's local backlight first and reports when no
// controllable backlight is available.
Singleton {
    id: root

    property bool available: false
    property bool ready: false
    property real value: 0.5
    property real pendingValue: value

    function clamp(value) {
        return Math.max(0.01, Math.min(1, value))
    }

    function refresh() {
        readProcess.running = true
    }

    function setBrightness(value) {
        if (!root.available)
            return

        root.pendingValue = root.clamp(value)
        writeProcess.command = ["brightnessctl", "--class", "backlight", "set", `${Math.round(root.pendingValue * 100)}%`, "--quiet"]
        writeProcess.running = true
    }

    Component.onCompleted: root.refresh()

    Process {
        id: readProcess

        command: ["brightnessctl", "--class", "backlight", "--machine-readable"]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim().split("\n").find(entry => entry.split(",")[1] === "backlight")
                const fields = line ? line.split(",") : []
                const current = Number(fields[2])
                const maximum = Number(fields[3])

                root.available = Number.isFinite(current) && Number.isFinite(maximum) && maximum > 0
                root.ready = true
                if (root.available)
                    root.value = Math.max(0, Math.min(1, current / maximum))
            }
        }
    }

    Process {
        id: writeProcess

        onExited: root.refresh()
    }
}
