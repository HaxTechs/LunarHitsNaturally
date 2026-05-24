pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        ClockLabWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
