pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Hyprsunset is optional in Lunar. The service exposes an unavailable state
// rather than pretending night light works when the executable is absent.
Singleton {
    id: root

    property bool available: false
    property bool enabled: false
    property int colorTemperature: 5000
    property int neutralTemperature: 6000

    function refresh() {
        if (root.available)
            stateProcess.running = true
    }

    function setEnabled(enabled) {
        if (!root.available)
            return

        root.enabled = enabled
        Quickshell.execDetached(["hyprsunset"])
        commandTimer.restart()
    }

    function toggle() {
        root.setEnabled(!root.enabled)
    }

    Process {
        id: availabilityProcess

        command: ["sh", "-c", "command -v hyprsunset"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.available = text.trim().length > 0
                root.refresh()
            }
        }
    }

    Timer {
        id: commandTimer

        interval: 180
        repeat: false
        onTriggered: {
            stateCommand.command = ["hyprctl", "hyprsunset", "temperature", `${root.enabled ? root.colorTemperature : root.neutralTemperature}`]
            stateCommand.running = true
        }
    }

    Process {
        id: stateCommand

        onExited: root.refresh()
    }

    Process {
        id: stateProcess

        command: ["hyprctl", "hyprsunset", "temperature"]
        stdout: StdioCollector {
            onStreamFinished: {
                const temperature = Number(text.trim())
                if (Number.isFinite(temperature))
                    root.enabled = temperature !== root.neutralTemperature
            }
        }
    }
}
