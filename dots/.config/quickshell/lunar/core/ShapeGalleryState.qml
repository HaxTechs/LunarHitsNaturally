pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string filePath: "/tmp/lunar-shape-gallery.state"
    property bool visible: false

    Component.onCompleted: {
        Quickshell.execDetached(["touch", root.filePath])
        startupReload.start()
    }

    function applyFromDisk() {
        root.visible = stateFile.loaded && stateFile.text().trim() === "open"
    }

    function persist() {
        stateFile.setText(root.visible ? "open\n" : "closed\n")
    }

    function toggle() {
        root.visible = !root.visible
        root.persist()
    }

    function open() {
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
            if (error === FileViewError.FileNotFound)
                root.visible = false
        }
    }

    Timer {
        id: startupReload
        interval: 120
        repeat: false
        onTriggered: stateFile.reload()
    }
}
