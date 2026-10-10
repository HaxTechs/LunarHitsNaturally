pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    readonly property string filePath: "/tmp/lunar-command-center.state"
    property bool visible: false
    property string currentPage: "wallpapers"
    property string currentSettingsSection: "interface"
    property string targetMonitorName: ""
    property string searchQuery: ""
    property bool searchActive: false

    onVisibleChanged: {
        if (!root.visible) {
            root.searchQuery = ""
            root.searchActive = false
        }
    }

    Component.onCompleted: {
        Quickshell.execDetached(["touch", root.filePath])
        startupReload.start()
    }

    function applyFromDisk() {
        if (!stateFile.loaded)
            return

        const parts = stateFile.text().trim().split(/\s+/)
        root.visible = parts[0] === "open"
        if (parts.length > 1 && parts[1])
            root.currentPage = parts[1]
        root.targetMonitorName = parts.length > 2 ? parts[2] : ""

        if (root.visible && !root.targetMonitorName)
            root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
    }

    function persist() {
        stateFile.setText(`${root.visible ? "open" : "closed"} ${root.currentPage} ${root.targetMonitorName}\n`)
    }

    function setPage(pageId) {
        if (!pageId)
            return

        if (root.currentPage !== pageId) {
            root.searchQuery = ""
            root.searchActive = false
        }

        root.currentPage = pageId
        root.persist()
    }

    function setSearchQuery(query) {
        root.searchQuery = query || ""
    }

    function activateSearch() {
        root.searchActive = true
    }

    function deactivateSearch() {
        if (!root.searchQuery)
            root.searchActive = false
    }

    function clearSearch() {
        root.searchQuery = ""
        root.searchActive = false
    }

    function toggle() {
        root.visible = !root.visible
        if (root.visible)
            root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
        root.persist()
    }

    function open(pageId = "") {
        if (pageId)
            root.currentPage = pageId

        root.visible = true
        root.targetMonitorName = Hyprland.focusedMonitor?.name || ""
        root.persist()
    }

    function openOnMonitor(pageId = "", monitorName = "") {
        if (pageId)
            root.currentPage = pageId

        root.visible = true
        root.targetMonitorName = monitorName || Hyprland.focusedMonitor?.name || ""
        root.persist()
    }

    function close() {
        root.visible = false
        root.searchQuery = ""
        root.searchActive = false
        root.persist()
    }

    // qs -c lunar ipc call commandCenter close
    // qs -c lunar ipc call commandCenter toggle
    // qs -c lunar ipc call commandCenter open <pageId>
    IpcHandler {
        target: "commandCenter"

        function open(pageId: string): void {
            if (pageId && pageId.includes(":")) {
                const parts = pageId.split(":")
                root.currentSettingsSection = parts[1]
                root.open(parts[0])
            } else {
                root.open(pageId)
            }
        }

        function close(): void {
            root.close()
        }

        function toggle(): void {
            root.toggle()
        }
    }

    FileView {
        id: stateFile
        path: root.filePath
        watchChanges: true

        onFileChanged: stateFile.reload()
        onLoaded: root.applyFromDisk()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                root.visible = false
                root.currentPage = "wallpapers"
            }
        }
    }

    Timer {
        id: startupReload
        interval: 120
        repeat: false
        onTriggered: stateFile.reload()
    }
}