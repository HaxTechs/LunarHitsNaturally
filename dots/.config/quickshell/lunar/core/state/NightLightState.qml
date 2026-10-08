pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "../config"

Singleton {
    id: root

    property bool available: false
    readonly property bool enabled: ConfigStore.ready && Boolean(ConfigStore.options.ui.nightLightEnabled)
    property int colorTemperature: 4500

    function setEnabled(val) {
        if (!root.available)
            return
        ConfigStore.setNightLightEnabled(val)
    }

    function toggle() {
        root.setEnabled(!root.enabled)
    }

    function applyState() {
        if (!root.available)
            return

        if (root.enabled) {
            enableProcess.running = true
        } else {
            disableProcess.running = true
        }
    }

    onEnabledChanged: root.applyState()

    Process {
        id: availabilityProcess
        command: ["sh", "-c", "command -v hyprsunset"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.available = text.trim().length > 0
                if (root.available)
                    root.applyState()
            }
        }
    }

    Process {
        id: enableProcess
        command: ["sh", "-c", "if ! pidof hyprsunset >/dev/null; then hyprsunset --identity >/dev/null 2>&1 & sleep 0.35; fi; hyprctl hyprsunset temperature " + root.colorTemperature]
    }

    Process {
        id: disableProcess
        command: ["sh", "-c", "if pidof hyprsunset >/dev/null; then hyprctl hyprsunset identity; fi"]
    }
}
