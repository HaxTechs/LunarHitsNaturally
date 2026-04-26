pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        CommandCenterWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
