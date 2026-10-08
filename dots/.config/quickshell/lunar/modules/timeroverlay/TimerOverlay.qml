pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        TimerOverlayWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
