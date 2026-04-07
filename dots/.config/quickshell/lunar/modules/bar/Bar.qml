pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import "."

Scope {
    Variants {
        model: Quickshell.screens

        BarWindow {
            required property var modelData
            screenModel: modelData
        }
    }
}
