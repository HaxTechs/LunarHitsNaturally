pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "../.."

Singleton {
    id: root

    property bool darkMode: true
    property bool changing: false

    function readActiveScheme(content) {
        try {
            const activeScheme = JSON.parse(content)
            root.darkMode = (activeScheme.mode || "dark") === "dark"
        } catch (error) {
            console.warn("AppearanceState: failed to read the active color scheme:", error)
        }
    }

    function setDarkMode(dark) {
        if (root.changing || root.darkMode === dark)
            return

        root.changing = true
        modeProcess.command = [`${Paths.hyprRoot}/scripts/wallpaper.sh`, "mode", dark ? "dark" : "light"]
        modeProcess.running = true
    }

    function toggleDarkMode() {
        root.setDarkMode(!root.darkMode)
    }

    FileView {
        id: activeSchemeFile

        path: `${Paths.stateRoot}/lunar/active-scheme.json`
        watchChanges: true
        onLoaded: root.readActiveScheme(text())
        onTextChanged: if (loaded) root.readActiveScheme(text())
    }

    Process {
        id: modeProcess

        onExited: {
            root.changing = false
            activeSchemeFile.reload()
        }
    }
}
