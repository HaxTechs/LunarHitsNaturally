pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        DesktopContextWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
