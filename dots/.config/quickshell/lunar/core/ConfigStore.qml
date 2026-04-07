pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

import "."

Singleton {
    id: root

    readonly property alias options: configAdapter
    readonly property string filePath: Paths.lunarConfigFile
    property bool ready: false

    function reload() {
        configFile.reload()
    }

    Timer {
        id: reloadTimer
        interval: 100
        repeat: false
        onTriggered: configFile.reload()
    }

    Timer {
        id: writeTimer
        interval: 100
        repeat: false
        onTriggered: configFile.writeAdapter()
    }

    FileView {
        id: configFile
        path: root.filePath
        watchChanges: true

        onFileChanged: reloadTimer.restart()
        onAdapterUpdated: writeTimer.restart()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            console.warn(`Config load failed for ${root.filePath}: ${error}`)
            if (error === FileViewError.FileNotFound) {
                writeTimer.restart()
            }
        }

        adapter: JsonAdapter {
            id: configAdapter

            property int version: 2

            property JsonObject bar: JsonObject {
                property string position: "top"
                property int horizontalMargin: 8
                property int verticalMargin: 6
                property int radius: 22
                property bool translucent: true
                property bool showScreenName: true
            }

            property JsonObject clock: JsonObject {
                property bool use24Hour: false
                property bool showSeconds: false
            }
        }
    }
}
