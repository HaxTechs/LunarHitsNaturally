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
import "../modules/screenshot"
import "../modules/wosd"
import "../modules/calculator"
import "../modules/osd"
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
    Screenshot {}
    ShapeGallery {}
    TestPanel {}
    TimerOverlay {}
    Wosd {}
    Calculator {}
    Osd {}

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

    IpcHandler {
        target: "lunar.screenshot"

        function popup(jsonOptions: string): void {
            ScreenshotState.show(jsonOptions)
        }

        function ocrToast(jsonOptions: string): void {
            ScreenshotState.showOcrToast(jsonOptions)
        }

        function copy(): void {
            ScreenshotState.copyToClipboard()
        }

        function ocr(): void {
            ScreenshotState.runOcr()
        }

        function edit(): void {
            ScreenshotState.editWithSatty()
        }

        function discard(): void {
            ScreenshotState.discard()
        }

        function dismiss(): void {
            ScreenshotState.dismiss()
        }
    }

    IpcHandler {
        target: "lunar.sysmon"

        function toggle(): void {
            PopupState.request("sysmon")
        }

        function open(): void {
            PopupState.request("sysmon")
        }

        function close(): void {
            if (PopupState.activeShape === "sysmon") {
                PopupState.close()
            }
        }
    }

    IpcHandler {
        target: "lunar.calculator"

        function toggle(): void {
            CalculatorState.toggle()
        }

        function open(): void {
            CalculatorState.open()
        }

        function close(): void {
            CalculatorState.close()
        }

        function input(chars: string): void {
            for (let i = 0; i < chars.length; i++) {
                const c = chars[i]
                if (c >= '0' && c <= '9') CalculatorState.inputDigit(c)
                else if (c === '.') CalculatorState.inputDecimal()
                else if (c === '+') CalculatorState.inputOperator("+")
                else if (c === '-') CalculatorState.inputOperator("−")
                else if (c === '*' || c === 'x' || c === '×') CalculatorState.inputOperator("×")
                else if (c === '/' || c === '÷') CalculatorState.inputOperator("÷")
                else if (c === '^') CalculatorState.inputOperator("^")
                else if (c === '%') CalculatorState.percentage()
                else if (c === '(' || c === ')') CalculatorState.inputParenthesis()
                else if (c === '=') CalculatorState.calculate()
            }
        }

        function calculate(): void {
            CalculatorState.calculate()
        }

        function clear(): void {
            CalculatorState.clear()
        }

        function toggleHistory(): void {
            CalculatorState.toggleHistory()
        }
    }

    IpcHandler {
        target: "lunar.music"

        function toggle(): void {
            PopupState.request("music")
        }

        function open(): void {
            if (PopupState.activeShape !== "music")
                PopupState.request("music")
        }

        function close(): void {
            if (PopupState.activeShape === "music")
                PopupState.close()
        }

        function playPause(): void {
            MediaState.togglePlaying()
        }

        function next(): void {
            MediaState.next()
        }

        function previous(): void {
            MediaState.previous()
        }
    }

    IpcHandler {
        target: "lunar.osd"

        function launch(name: string): void {
            OsdState.launchApp(name, "")
        }

        function launchWithIcon(name: string, icon: string): void {
            OsdState.launchApp(name, icon)
        }

        function volume(action: string): void {
            OsdState.handleVolume(action, "")
        }

        function volumeSet(val: string): void {
            OsdState.handleVolume("set", val)
        }

        function brightness(value: string): void {
            OsdState.handleBrightness(value, "")
        }

        function lock(name: string, state: string): void {
            OsdState.handleLock(name, state)
        }

        function display(mode: string, title: string, value: string, icon: string): void {
            OsdState.showCustom(mode, title, parseFloat(value) || 0.5, icon)
        }

        function hide(): void {
            OsdState.dismiss()
        }
    }
}
