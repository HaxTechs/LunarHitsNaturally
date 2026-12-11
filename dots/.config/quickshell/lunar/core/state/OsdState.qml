pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets

import "../.."
import "../../theme"

Singleton {
    id: root

    // ─── Public State Properties ─────────────────────────────────────────────────
    property bool active: false
    property string targetMonitorName: ""
    property string mode: "volume" // "volume" | "mic" | "brightness" | "lock" | "launch" | "custom"

    // UI Content
    property string icon: "volume_up"
    property string appIcon: ""
    property bool isAppIcon: false
    property string title: "Volume"
    property string subtitle: ""
    property real value: 0.0          // 0.0 to 1.5
    property string valueText: "0%"
    property bool isMuted: false
    property bool isBoosted: false

    // App Launching State
    property string appName: ""
    property bool pendingLaunch: false
    property string pendingAppName: ""
    property string pendingAppIcon: ""

    // Internal Change Detection (prevent startup pops)
    property bool systemReady: false
    property real lastVolume: -1
    property bool lastMuted: false
    property real lastMicVolume: -1
    property bool lastMicMuted: false
    property real lastBrightness: -1

    // ─── Known App Name Formatting Dictionary ───────────────────────────────────
    readonly property var appNameMap: ({
        "google-chrome-stable": "Google Chrome",
        "google-chrome": "Google Chrome",
        "chrome": "Google Chrome",
        "chromium": "Chromium",
        "firefox": "Firefox",
        "zen-browser": "Zen Browser",
        "zen": "Zen Browser",
        "brave": "Brave Browser",
        "brave-browser": "Brave Browser",
        "microsoft-edge-stable": "Microsoft Edge",
        "opera": "Opera",
        "librewolf": "LibreWolf",
        "code": "Visual Studio Code",
        "codium": "VSCodium",
        "cursor": "Cursor AI",
        "zed": "Zed Editor",
        "zeditor": "Zed Editor",
        "kate": "Kate",
        "gnome-text-editor": "Text Editor",
        "dolphin": "Dolphin",
        "nautilus": "Files",
        "nemo": "Files",
        "thunar": "Thunar",
        "kitty": "Kitty Terminal",
        "foot": "Foot Terminal",
        "alacritty": "Alacritty",
        "wezterm": "WezTerm",
        "pavucontrol": "Volume Control",
        "pavucontrol-qt": "Volume Control",
        "gnome-control-center": "Settings",
        "systemsettings": "System Settings",
        "gnome-system-monitor": "Task Manager",
        "btop": "Btop",
        "spotify": "Spotify",
        "discord": "Discord",
        "vesktop": "Discord (Vesktop)",
        "webcord": "Discord",
        "obsidian": "Obsidian",
        "steam": "Steam",
        "gimp": "GIMP",
        "blender": "Blender",
        "inkscape": "Inkscape",
        "vlc": "VLC Media Player",
        "mpv": "MPV Player",
        "rofi": "Application Launcher"
    })

    function formatAppName(raw) {
        if (!raw) return "Application"
        const clean = raw.trim().toLowerCase()
        if (appNameMap[clean]) return appNameMap[clean]

        // If camelCase or PascalCase or already Title Case, return as is
        if (raw.indexOf(" ") !== -1 || /[A-Z]/.test(raw)) {
            return raw
        }

        // Capitalize words
        return clean.split(/[-_]+/).map(w => w.charAt(0).toUpperCase() + w.slice(1)).join(" ")
    }

    // ─── Startup Grace Timer ────────────────────────────────────────────────────
    Timer {
        id: startupTimer
        interval: 1200
        running: true
        repeat: false
        onTriggered: {
            root.lastVolume = AudioState.volume
            root.lastMuted = AudioState.muted
            root.lastMicVolume = AudioState.microphoneVolume
            root.lastMicMuted = AudioState.microphoneMuted
            root.lastBrightness = BrightnessState.value
            root.systemReady = true
        }
    }

    // ─── Auto-Dismiss Timers ─────────────────────────────────────────────────────
    Timer {
        id: autoHideTimer
        interval: 1800
        repeat: false
        onTriggered: {
            if (root.mode !== "launch") {
                root.dismiss()
            }
        }
    }

    Timer {
        id: launchDelayTimer
        interval: 240 // 240ms delay: instant apps never flicker, slow apps show feedback
        repeat: false
        onTriggered: {
            console.log("[OsdState] launchDelayTimer triggered! pendingLaunch:", root.pendingLaunch, "appName:", root.pendingAppName)
            if (!root.pendingLaunch) return
            root.mode = "launch"
            root.appName = root.pendingAppName
            root.appIcon = root.pendingAppIcon
            root.isAppIcon = !!root.pendingAppIcon
            root.title = "Launching"
            root.subtitle = root.pendingAppName
            root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
            root.active = true
            safetyTimeoutTimer.restart()
        }
    }

    Timer {
        id: safetyTimeoutTimer
        interval: 5500 // Safety timeout: prevents stuck OSD if app fails to map
        repeat: false
        onTriggered: {
            root.dismiss()
        }
    }

    // ─── Trigger Functions ───────────────────────────────────────────────────────
    function showVolume(vol, muted) {
        // Cancel any pending launch feedback if user touches volume
        launchDelayTimer.stop()
        safetyTimeoutTimer.stop()
        root.pendingLaunch = false

        root.mode = "volume"
        root.isAppIcon = false
        root.isMuted = muted
        root.value = Math.max(0, vol)
        root.isBoosted = root.value > 1.0

        if (muted) {
            root.icon = "volume_off"
            root.title = "Muted"
            root.valueText = "Muted"
        } else if (root.value <= 0.01) {
            root.icon = "volume_mute"
            root.title = "Volume"
            root.valueText = "0%"
        } else if (root.value < 0.35) {
            root.icon = "volume_down"
            root.title = "Volume"
            root.valueText = Math.round(root.value * 100) + "%"
        } else {
            root.icon = "volume_up"
            root.title = root.isBoosted ? "Volume Boost" : "Volume"
            root.valueText = Math.round(root.value * 100) + "%" + (root.isBoosted ? " Boost" : "")
        }

        root.subtitle = AudioState.outputName || "Audio Output"
        root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
        root.active = true
        autoHideTimer.restart()
    }

    function showMic(vol, muted) {
        launchDelayTimer.stop()
        safetyTimeoutTimer.stop()
        root.pendingLaunch = false

        root.mode = "mic"
        root.isAppIcon = false
        root.isMuted = muted
        root.value = Math.max(0, Math.min(1.0, vol))
        root.isBoosted = false
        root.icon = muted ? "mic_off" : "mic"
        root.title = muted ? "Microphone Muted" : "Microphone"
        root.subtitle = AudioState.inputName || "Audio Input"
        root.valueText = muted ? "Muted" : (Math.round(root.value * 100) + "%")

        root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
        root.active = true
        autoHideTimer.restart()
    }

    function showBrightness(val, targetName) {
        launchDelayTimer.stop()
        safetyTimeoutTimer.stop()
        root.pendingLaunch = false

        root.mode = "brightness"
        root.isAppIcon = false
        root.isMuted = false
        root.isBoosted = false
        root.value = Math.max(0.01, Math.min(1.0, val))

        if (root.value < 0.35) {
            root.icon = "brightness_low"
        } else if (root.value < 0.70) {
            root.icon = "brightness_medium"
        } else {
            root.icon = "brightness_high"
        }

        root.title = "Brightness"
        root.subtitle = targetName || (Hyprland.focusedMonitor?.name || "Display")
        root.valueText = Math.round(root.value * 100) + "%"

        root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
        root.active = true
        autoHideTimer.restart()
    }

    function showLock(name, enabled) {
        root.mode = "lock"
        root.isAppIcon = false
        root.isMuted = !enabled
        root.isBoosted = false
        root.icon = "lock"
        root.title = name || "Caps Lock"
        root.subtitle = enabled ? "Enabled" : "Disabled"
        root.valueText = enabled ? "ON" : "OFF"
        root.value = enabled ? 1.0 : 0.0

        root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
        root.active = true
        autoHideTimer.restart()
    }

    function launchApp(rawName, customIcon) {
        if (!rawName) return
        const formatted = formatAppName(rawName)
        let resolvedIcon = customIcon || ""

        if (!resolvedIcon && typeof AppSearchService !== "undefined" && AppSearchService) {
            try {
                const res = AppSearchService.search(rawName)
                if (res && res.top) {
                    const appEntry = res.top
                    const iconName = appEntry.icon || ""
                    if (iconName !== "") {
                        const candidate = Quickshell.iconPath(iconName, true)
                        if (candidate && candidate !== "") {
                            resolvedIcon = candidate
                        }
                    }
                }
            } catch (e) {}
        }

        if (!resolvedIcon) {
            const candidate = Quickshell.iconPath(rawName.toLowerCase(), true)
            if (candidate && candidate !== "") {
                resolvedIcon = candidate
            }
        }

        root.pendingAppName = formatted
        root.pendingAppIcon = resolvedIcon
        root.pendingLaunch = true
        launchDelayTimer.restart()
    }

    function onAppWindowOpened(windowData) {
        // Cancel launch feedback immediately
        if (launchDelayTimer.running) {
            launchDelayTimer.stop()
            root.pendingLaunch = false
            return
        }

        if (root.active && root.mode === "launch") {
            root.dismiss()
        }
    }

    function dismiss() {
        root.active = false
        root.pendingLaunch = false
        launchDelayTimer.stop()
        safetyTimeoutTimer.stop()
        autoHideTimer.stop()
    }

    // ─── Reactive Hardware Listeners ────────────────────────────────────────────
    Connections {
        target: AudioState

        function onVolumeChanged() {
            if (!root.systemReady) return
            if (Math.abs(AudioState.volume - root.lastVolume) < 0.005) return
            root.lastVolume = AudioState.volume
            root.showVolume(AudioState.volume, AudioState.muted)
        }

        function onMutedChanged() {
            if (!root.systemReady) return
            root.lastMuted = AudioState.muted
            root.showVolume(AudioState.volume, AudioState.muted)
        }

        function onMicrophoneVolumeChanged() {
            if (!root.systemReady) return
            if (Math.abs(AudioState.microphoneVolume - root.lastMicVolume) < 0.005) return
            root.lastMicVolume = AudioState.microphoneVolume
            root.showMic(AudioState.microphoneVolume, AudioState.microphoneMuted)
        }

        function onMicrophoneMutedChanged() {
            if (!root.systemReady) return
            root.lastMicMuted = AudioState.microphoneMuted
            root.showMic(AudioState.microphoneVolume, AudioState.microphoneMuted)
        }
    }

    Connections {
        target: BrightnessState

        function onValueChanged() {
            if (!root.systemReady) return
            if (Math.abs(BrightnessState.value - root.lastBrightness) < 0.01) return
            root.lastBrightness = BrightnessState.value
            root.showBrightness(BrightnessState.value, "")
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (!event) return
            const evName = event.name || ""
            if (evName === "openwindow") {
                if (root.pendingLaunch || (root.active && root.mode === "launch")) {
                    root.onAppWindowOpened(event.data || "")
                }
            }
        }
    }

    // ─── IPC Interface Handlers ─────────────────────────────────────────────────
    function handleVolume(action, valStr) {
        if (action === "up") {
            AudioState.setVolume(AudioState.volume + 0.05)
        } else if (action === "down") {
            AudioState.setVolume(AudioState.volume - 0.05)
        } else if (action === "mute") {
            AudioState.toggleMute()
        } else if (action === "set") {
            const n = parseFloat(valStr)
            if (!isNaN(n)) AudioState.setVolume(n)
        }
    }

    function handleBrightness(val, target) {
        const v = typeof val === "number" ? val : parseFloat(val)
        if (!isNaN(v)) {
            const fraction = v > 1.0 ? v / 100.0 : v
            root.showBrightness(fraction, target || "")
        }
    }

    function handleLock(name, state) {
        const enabled = state === "on" || state === "true" || state === "1" || state === "toggle"
        root.showLock(name, enabled)
    }

    function showCustom(customMode, customTitle, customVal, customIcon) {
        root.mode = customMode || "custom"
        root.isAppIcon = false
        root.title = customTitle || "Notification"
        root.value = typeof customVal === "number" ? customVal : 0.5
        root.valueText = Math.round(root.value * 100) + "%"
        root.icon = customIcon || "info"
        root.subtitle = ""
        root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
        root.active = true
        autoHideTimer.restart()
    }
}
