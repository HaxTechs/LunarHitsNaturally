pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

import "../config"

Singleton {
    id: root

    property string currentLayout: "dwindle"
    property string masterOrientation: "left"
    property int masterFactor: 55
    property int scrollingColumnWidth: 50
    property bool dwindleSmartSplit: false
    property bool dwindlePreserveSplit: true
    property bool dwindleSmartResizing: false
    property bool scrollingFullscreenOnOne: false
    property bool scrollingFollowFocus: true

    readonly property string stateFilePath: `${Paths.stateRoot}/hypr/active_layout`

    readonly property var availableLayouts: [
        {
            id: "dwindle",
            name: "Dwindle",
            subtitle: "BSP Spiral Tiling",
            icon: "call_split",
            engineType: "Built-in",
            description: "Binary space partitioning splits window areas along recursive golden spiral cuts."
        },
        {
            id: "master",
            name: "Master & Stack",
            subtitle: "Primary + Slave Stack",
            icon: "view_sidebar",
            engineType: "Built-in",
            description: "One prominent master pane, with secondary slave windows stacked cleanly beside it."
        },
        {
            id: "scrolling",
            name: "Scrolling",
            subtitle: "PaperWM Infinite Tape",
            icon: "view_carousel",
            engineType: "Built-in",
            description: "Infinite horizontal window strip. Windows glide seamlessly into center stage as focus shifts."
        },
        {
            id: "monocle",
            name: "Monocle",
            subtitle: "Single Focused Deck",
            icon: "tab",
            engineType: "Built-in",
            description: "Single window maximized across the workspace with distraction-free cycling through the deck."
        },
        {
            id: "lua:columns",
            name: "Columns",
            subtitle: "Equal Vertical Columns",
            icon: "view_week",
            engineType: "Lua Engine",
            description: "Custom Lua layout placing all windows into equal-width vertical columns side by side."
        },
        {
            id: "lua:grid",
            name: "Grid",
            subtitle: "Balanced 2D Matrix",
            icon: "grid_view",
            engineType: "Lua Engine",
            description: "Custom Lua layout arranging windows into a symmetrical balanced row-and-column matrix."
        }
    ]

    readonly property var currentLayoutInfo: {
        for (let i = 0; i < root.availableLayouts.length; i++) {
            if (root.availableLayouts[i].id === root.currentLayout)
                return root.availableLayouts[i]
        }
        return root.availableLayouts[0]
    }

    function syncStateText(text) {
        const trimmed = (text || "").trim()
        if (trimmed && trimmed.length > 0) {
            root.currentLayout = trimmed
        }
    }

    function setLayout(layoutId) {
        if (!layoutId) return
        root.currentLayout = layoutId
        setLayoutProc.command = ["hyprctl", "eval", `layout_set('${layoutId}')`]
        setLayoutProc.running = true
    }

    function cycleLayout() {
        cycleLayoutProc.running = true
    }

    function setMasterOrientation(orientation) {
        root.masterOrientation = orientation
        runEval(`hl.config({ master = { orientation = '${orientation}' } })`)
    }

    function setMasterFactor(factorPct) {
        root.masterFactor = Math.max(20, Math.min(80, Math.round(factorPct)))
        const ratio = (root.masterFactor / 100).toFixed(2)
        runEval(`hl.config({ master = { mfact = ${ratio} } })`)
    }

    function setScrollingColumnWidth(widthPct) {
        root.scrollingColumnWidth = Math.max(25, Math.min(100, Math.round(widthPct)))
        const ratio = (root.scrollingColumnWidth / 100).toFixed(2)
        runEval(`hl.config({ scrolling = { column_width = ${ratio} } })`)
    }

    function setDwindleSmartSplit(enabled) {
        root.dwindleSmartSplit = !!enabled
        runEval(`hl.config({ dwindle = { smart_split = ${enabled ? "true" : "false"} } })`)
    }

    function setDwindlePreserveSplit(enabled) {
        root.dwindlePreserveSplit = !!enabled
        runEval(`hl.config({ dwindle = { preserve_split = ${enabled ? "true" : "false"} } })`)
    }

    function runEval(code) {
        const proc = evalProcComponent.createObject(root, { command: ["hyprctl", "eval", code] })
        if (proc) proc.running = true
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
        id: setLayoutProc
        onExited: stateFile.reload()
    }

    Process {
        id: cycleLayoutProc
        command: ["hyprctl", "eval", "layout_cycle()"]
        onExited: stateFile.reload()
    }

    Component {
        id: evalProcComponent
        Process {
            id: evalProc
            onExited: evalProc.destroy()
        }
    }
}
