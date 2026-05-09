pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        WorkspaceOsdWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
