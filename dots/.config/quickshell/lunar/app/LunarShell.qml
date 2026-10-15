import QtQuick
import Quickshell
import Quickshell.Io

import ".."
import "../modules/bar"
import "../modules/clocklab"
import "../modules/commandcenter"
import "../modules/desktopcontext"
import "../modules/dialog"
import "../modules/shapegallery"
import "../modules/testpanel"
import "../modules/timeroverlay"
import "../modules/wosd"
import "../theme"
import "../core/dialog"

ShellRoot {
    id: root

    Component.onCompleted: {
        Quickshell.watchFiles = true
        ThemeLoader.reload()
    }

    Bar {}
    ClockLab {}
    CommandCenter {}
    DesktopContext {}
    DialogHost {}
    ShapeGallery {}
    TestPanel {}
    TimerOverlay {}
    Wosd {}

    IpcHandler {
        target: "lunar.clock-lab"

        function toggle(): void {
            ClockLabState.toggle()
        }

        function open(): void {
            ClockLabState.open()
        }

        function close(): void {
            ClockLabState.close()
        }
    }

    IpcHandler {
        target: "lunar.timer"

        function start(minutes: int): void {
            if (minutes && minutes > 0) {
                LunarTimerState.setMinutes = minutes
                LunarTimerState.setSeconds = 0
            }
            LunarTimerState.start()
        }

        function pause(): void {
            LunarTimerState.pause()
        }

        function toggle(): void {
            LunarTimerState.toggleStartPause()
        }

        function reset(): void {
            LunarTimerState.reset()
        }
    }

    IpcHandler {
        target: "lunar.command-center"

        function toggle(): void {
            CommandCenterState.toggle()
        }

        function open(): void {
            CommandCenterState.open()
        }

        function close(): void {
            CommandCenterState.close()
        }
    }

    IpcHandler {
        target: "lunar.testpanel"

        function toggle(): void {
            TestPanelState.toggle()
        }

        function open(): void {
            TestPanelState.open()
        }

        function close(): void {
            TestPanelState.close()
        }
    }

    IpcHandler {
        target: "lunar.shapes"

        function toggle(): void {
            ShapeGalleryState.toggle()
        }

        function open(): void {
            ShapeGalleryState.open()
        }

        function close(): void {
            ShapeGalleryState.close()
        }
    }

    IpcHandler {
        target: "lunar.workspace-numbers"

        function down(): void {
            WorkspaceUiState.setSuperDown(true)
        }

        function up(): void {
            WorkspaceUiState.setSuperDown(false)
        }
    }

    IpcHandler {
        target: "lunar.workspace-peek"

        function peek(workspaceId: string): void {
            WorkspaceUiState.togglePeek(parseInt(workspaceId, 10) || 0)
        }

        function open(workspaceId: string): void {
            WorkspaceUiState.openPeek(parseInt(workspaceId, 10) || 0)
        }

        function close(): void {
            WorkspaceUiState.closePeek()
        }

        function toggleTips(): void {
            WorkspaceUiState.togglePeekTips()
        }

        function openTips(): void {
            WorkspaceUiState.peekTipsOpen = true
        }
    }

    IpcHandler {
        target: "lunar.bar"

        function toggleAutoHide(): void {
            ConfigStore.toggleBarAutoHide()
        }

        function setAutoHide(value: bool): void {
            ConfigStore.setBarAutoHide(value)
        }

        function enableAutoHide(): void {
            ConfigStore.setBarAutoHide(true)
        }

        function disableAutoHide(): void {
            ConfigStore.setBarAutoHide(false)
        }
    }

    IpcHandler {
        target: "lunar.notifications"

        function toggle(): void {
            PopupState.request("notifications")
        }

        function open(): void {
            if (PopupState.activeShape !== "notifications") {
                PopupState.request("notifications")
            }
        }

        function close(): void {
            if (PopupState.activeShape === "notifications") {
                PopupState.close()
            }
        }
    }

    IpcHandler {
        target: "lunar.quick-settings"

        function toggle(): void {
            PopupState.request("quick-settings")
        }

        function open(): void {
            if (PopupState.activeShape !== "quick-settings") {
                PopupState.request("quick-settings")
            }
        }

        function close(): void {
            if (PopupState.activeShape === "quick-settings") {
                PopupState.close()
            }
        }

        function togglePower(): void {
            PopupState.request("quick-settings:power")
        }

        function openWifi(): void {
            PopupState.request("quick-settings:wifi")
        }

        function openBluetooth(): void {
            PopupState.request("quick-settings:bluetooth")
        }
    }

    IpcHandler {
        target: "lunar.dialog"

        function confirm(jsonOptions: string): void {
            try {
                var opts = JSON.parse(jsonOptions)
                LunarDialog.confirm(opts)
            } catch (e) {
                console.error("[LunarDialog IPC] Error parsing confirm options:", e)
            }
        }

        function info(jsonOptions: string): void {
            try {
                var opts = JSON.parse(jsonOptions)
                LunarDialog.info(opts)
            } catch (e) {
                console.error("[LunarDialog IPC] Error parsing info options:", e)
            }
        }

        function prompt(jsonOptions: string): void {
            try {
                var opts = JSON.parse(jsonOptions)
                LunarDialog.prompt(opts)
            } catch (e) {
                console.error("[LunarDialog IPC] Error parsing prompt options:", e)
            }
        }

        function promptPassword(jsonOptions: string): void {
            try {
                var opts = JSON.parse(jsonOptions)
                LunarDialog.promptPassword(opts)
            } catch (e) {
                console.error("[LunarDialog IPC] Error parsing promptPassword options:", e)
            }
        }

        function close(): void {
            LunarDialog.close()
        }
    }
}
