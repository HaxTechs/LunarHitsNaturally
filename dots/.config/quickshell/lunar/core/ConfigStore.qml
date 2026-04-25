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

    function clampInt(value, min, max) {
        return Math.max(min, Math.min(max, Math.round(Number(value))))
    }

    function setBarPosition(value) {
        if (!["top", "bottom", "left", "right"].includes(value))
            return

        configAdapter.bar.position = value
    }

    function setBarHorizontalMargin(value) {
        configAdapter.bar.horizontalMargin = clampInt(value, 0, 64)
    }

    function setBarVerticalMargin(value) {
        configAdapter.bar.verticalMargin = clampInt(value, 0, 64)
    }

    function setBarOpacity(value) {
        configAdapter.bar.opacity = clampInt(value, 35, 100)
    }

    function setBarRadius(value) {
        configAdapter.bar.radius = clampInt(value, 0, 48)
    }

    function setBarShape(value) {
        if (!["slanted", "clamshell", "arch", "fan", "pill"].includes(value))
            return

        configAdapter.bar.shape = value
    }

    function setBarTranslucent(value) {
        configAdapter.bar.translucent = !!value
    }

    function setBarShowScreenName(value) {
        configAdapter.bar.showScreenName = !!value
    }

    function setClockUse24Hour(value) {
        configAdapter.clock.use24Hour = !!value
    }

    function setClockShowSeconds(value) {
        configAdapter.clock.showSeconds = !!value
    }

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

            property int version: 3

            property JsonObject bar: JsonObject {
                property string position: "top"
                property string shape: "slanted"
                property int horizontalMargin: 8
                property int verticalMargin: 6
                property int opacity: 72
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
