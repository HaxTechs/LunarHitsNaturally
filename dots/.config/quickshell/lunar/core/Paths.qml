pragma Singleton

import Quickshell

Singleton {
    readonly property string homeRoot: Quickshell.env("HOME") || ""
    readonly property string configRoot: Quickshell.env("XDG_CONFIG_HOME") || `${homeRoot}/.config`
    readonly property string stateRoot: Quickshell.env("XDG_STATE_HOME") || `${homeRoot}/.local/state`
    readonly property string shellRoot: Quickshell.shellDir
    readonly property string hyprRoot: `${configRoot}/hypr/hyprland`
    readonly property string hyprKeybindsFile: `${hyprRoot}/keybinds.conf`
    readonly property string lunarConfigRoot: `${configRoot}/lunar`
    readonly property string lunarConfigFile: `${lunarConfigRoot}/config.json`
    readonly property string lunarGeneratedRoot: `${stateRoot}/lunar/generated`
    readonly property string generatedColors: `${lunarGeneratedRoot}/quickshell/colors.json`
    readonly property string quickNotesFile: `${lunarConfigRoot}/quick-notes.json`
}
