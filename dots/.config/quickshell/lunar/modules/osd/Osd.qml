pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        OsdWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
