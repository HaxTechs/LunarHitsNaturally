pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "../core"
import "."

Singleton {
    id: root

    function applyColors(fileContent) {
        if (!fileContent || fileContent.length === 0)
            return

        try {
            const colors = JSON.parse(fileContent)
            Theme.primary = colors.primary || Theme.primary
            Theme.primaryForeground = colors.on_primary || Theme.primaryForeground
            Theme.secondary = colors.secondary || Theme.secondary
            Theme.surface = colors.surface || Theme.surface
            Theme.surfaceForeground = colors.on_surface || Theme.surfaceForeground
            Theme.background = colors.background || Theme.background
            Theme.backgroundForeground = colors.on_background || Theme.backgroundForeground
            Theme.outline = colors.outline || Theme.outline
            Theme.error = colors.error || Theme.error
        } catch (error) {
            console.warn("Lunar theme loader: failed to parse colors: " + error)
        }
    }

    function reload() {
        themeFile.reload()
    }

    FileView {
        id: themeFile
        path: Paths.generatedColors
        watchChanges: true

        onFileChanged: themeFile.reload()

        onLoadedChanged: {
            if (themeFile.loaded)
                root.applyColors(themeFile.text())
        }
    }
}
