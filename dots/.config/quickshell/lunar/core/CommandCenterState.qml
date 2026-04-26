pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string filePath: "/tmp/lunar-command-center.state"
    property bool visible: false
    property string currentPage: "wallpapers"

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
    }

    function persist() {
        stateFile.setText(`${root.visible ? "open" : "closed"} ${root.currentPage}\n`)
    }

    function setPage(pageId) {
        if (!pageId)
            return

        root.currentPage = pageId
        root.persist()
    }

    function toggle() {
        root.visible = !root.visible
        root.persist()
    }

    function open(pageId = "") {
        if (pageId)
            root.currentPage = pageId

        root.visible = true
        root.persist()
    }

    function close() {
        root.visible = false
        root.persist()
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
