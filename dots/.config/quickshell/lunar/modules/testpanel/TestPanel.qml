pragma ComponentBehavior: Bound

import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        TestPanelWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
