pragma Singleton

import Quickshell

Singleton {
    readonly property string shellRoot: Quickshell.shellDir
    readonly property string generatedColors: Quickshell.shellPath("generated/colors.json")
}
