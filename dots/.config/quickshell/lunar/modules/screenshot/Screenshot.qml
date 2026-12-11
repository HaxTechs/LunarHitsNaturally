pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        ScreenshotPillWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
