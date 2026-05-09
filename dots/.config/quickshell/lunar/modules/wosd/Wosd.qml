pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        WosdWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
