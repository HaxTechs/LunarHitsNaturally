pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland

// Uses the Wayland idle-inhibit protocol directly, matching End-4's caffeine
// implementation without a shell command or a separate daemon.
Singleton {
    id: root

    property alias enabled: idleInhibitor.enabled

    function toggle() {
        root.enabled = !root.enabled
    }

    IdleInhibitor {
        id: idleInhibitor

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
