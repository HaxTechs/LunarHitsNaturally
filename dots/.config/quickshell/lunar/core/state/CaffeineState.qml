pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

import "../config"

Singleton {
    id: root

    readonly property bool enabled: ConfigStore.ready && Boolean(ConfigStore.options.ui.caffeineEnabled)

    function toggle() {
        ConfigStore.setCaffeineEnabled(!root.enabled)
    }

    function setEnabled(val) {
        ConfigStore.setCaffeineEnabled(val)
    }

    onEnabledChanged: {
        inhibitProcess.running = root.enabled
        if (root.enabled) {
            hypridlePauseProcess.running = true
        } else {
            hypridleResumeProcess.running = true
        }
    }

    // Systemd session idle/sleep inhibitor
    Process {
        id: inhibitProcess
        command: ["systemd-inhibit", "--what=idle:sleep", "--who=lunar-caffeine", "--why=Caffeine active", "sleep", "infinity"]
        running: root.enabled
    }

    // Hypridle signals
    Process {
        id: hypridlePauseProcess
        command: ["sh", "-c", "pidof hypridle >/dev/null && killall -SIGSTOP hypridle || true"]
    }

    Process {
        id: hypridleResumeProcess
        command: ["sh", "-c", "pidof hypridle >/dev/null && killall -SIGCONT hypridle || true"]
    }

    // Quickshell Wayland idle inhibitor
    IdleInhibitor {
        id: idleInhibitor
        enabled: root.enabled

        window: PanelWindow {
            visible: true
            implicitWidth: 1
            implicitHeight: 1
            color: "transparent"
            anchors {
                right: true
                bottom: true
            }
            mask: Region { item: null }
        }
    }
}
