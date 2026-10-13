pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

import "../config"

Singleton {
    id: root

    property string currentPreset: "silk"

    readonly property string stateFilePath: `${Paths.stateRoot}/hypr/active_anim`

    readonly property var availablePresets: [
        {
            id: "silk",
            name: "Fluid Silk",
            subtitle: "Apple UIKit Spring Physics",
            badge: "Top Pick",
            icon: "water_drop",
            curves: "cubic-bezier(0.16, 1.0, 0.3, 1.0)",
            controlPoints: [0.16, 1.0, 0.3, 1.0],
            description: "Weighty, organic, velvety deceleration with critically damped settling. Zero cartoon bounce."
        },
        {
            id: "m3-expressive",
            name: "M3 Expressive",
            subtitle: "Pixel 9 Motion Architecture",
            badge: "Modern",
            icon: "motion_photos_auto",
            curves: "cubic-bezier(0.18, 0.89, 0.32, 1.05)",
            controlPoints: [0.18, 0.89, 0.32, 1.05],
            description: "Google Material Design motion with a subtle 5% expressive micro-bounce and snappy exit velocity."
        },
        {
            id: "bloom",
            name: "Bloom",
            subtitle: "Cinematic Quintic Motion",
            badge: "144Hz+",
            icon: "flare",
            curves: "cubic-bezier(0.19, 1.0, 0.22, 1.0)",
            controlPoints: [0.19, 1.0, 0.22, 1.0],
            description: "Grand, deliberate ease-out-quint curves where windows bloom smoothly from 78% scale. Built for high-refresh screens."
        },
        {
            id: "hyper",
            name: "Hyper Glide",
            subtitle: "Ultra-Fast Low Latency",
            badge: "Snappy",
            icon: "bolt",
            curves: "cubic-bezier(0.1, 1.0, 0.1, 1.0)",
            controlPoints: [0.1, 1.0, 0.1, 1.0],
            description: "Razor-sharp, sub-250ms transitions designed for rapid multitasking and maximum competitive responsiveness."
        },
        {
            id: "diablo",
            name: "Diablo Slide",
            subtitle: "Classic Bouncy Profile",
            badge: "Classic",
            icon: "local_fire_department",
            curves: "cubic-bezier(0.13, 0.99, 0.29, 1.1)",
            controlPoints: [0.13, 0.99, 0.29, 1.1],
            description: "The legacy Diablo-revamp curves with high overshoot bounce on window popin and slide."
        }
    ]

    readonly property var currentPresetInfo: {
        for (let i = 0; i < root.availablePresets.length; i++) {
            if (root.availablePresets[i].id === root.currentPreset)
                return root.availablePresets[i]
        }
        return root.availablePresets[0]
    }

    function syncStateText(content) {
        const trimmed = (content || "").trim()
        if (trimmed && trimmed.length > 0) {
            root.currentPreset = trimmed
        }
    }

    function setPreset(presetId) {
        if (!presetId) return
        root.currentPreset = presetId
        setPresetProc.command = ["hyprctl", "eval", `anim_set('${presetId}')`]
        setPresetProc.running = true
    }

    function cyclePreset() {
        cyclePresetProc.running = true
    }

    FileView {
        id: stateFile
        path: root.stateFilePath
        watchChanges: true
        onFileChanged: stateFile.reload()
        onLoaded: root.syncStateText(text())
        onTextChanged: if (loaded) root.syncStateText(text())
    }

    Process {
        id: setPresetProc
        onExited: stateFile.reload()
    }

    Process {
        id: cyclePresetProc
        command: ["hyprctl", "eval", "anim_cycle()"]
        onExited: stateFile.reload()
    }
}
