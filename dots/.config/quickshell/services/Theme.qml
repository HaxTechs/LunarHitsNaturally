pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property color primary: "#7fc8ff"
    property color secondary: "#b6c4ff"
    property color surface: "#171c24"
    property color surfaceForeground: "#e4e8f1"
    property color background: "#0d1118"
    property color backgroundForeground: "#f3f7ff"
    property color outline: "#384150"
    property color error: "#ffb4ab"

    function applyColors(fileContent) {
        if (!fileContent || fileContent.length === 0)
            return

        try {
            const colors = JSON.parse(fileContent)
            root.primary = colors.primary || root.primary
            root.secondary = colors.secondary || root.secondary
            root.surface = colors.surface || root.surface
            root.surfaceForeground = colors.on_surface || root.surfaceForeground
            root.background = colors.background || root.background
            root.backgroundForeground = colors.on_background || root.backgroundForeground
            root.outline = colors.outline || root.outline
            root.error = colors.error || root.error
        } catch (error) {
            console.warn("Lunar Theme: failed to parse generated colors: " + error)
        }
    }

    function reload() {
        themeFile.reload()
    }

    FileView {
        id: themeFile
        path: Qt.resolvedUrl("../generated/colors.json")
        watchChanges: true

        onFileChanged: themeFile.reload()

        onLoadedChanged: {
            if (themeFile.loaded)
                root.applyColors(themeFile.text())
        }
    }
}
