#!/bin/bash

set -euo pipefail

ACTION="${1:-}"
ROFI_LAUNCHER="$HOME/.config/rofi/launchers/styles/launcher.sh"
LAUNCH_FIRST_AVAILABLE="$HOME/.config/hypr/hyprland/scripts/launch_first_available.sh"
THEME_SWITCHER="$HOME/.config/hypr/hyprland/scripts/theme-switcher.sh"
QS_BIN="$(command -v qs || command -v quickshell || true)"
COMMAND_CENTER_STATE_FILE="/tmp/lunar-command-center.state"

safe_notify() {
    command -v notify-send >/dev/null 2>&1 || return 0
    notify-send "$@" >/dev/null 2>&1 || true
}

pick_clipboard_entry() {
    local selection

    if ! command -v cliphist >/dev/null 2>&1; then
        safe_notify "Lunar" "cliphist is not installed yet."
        return 1
    fi

    if ! command -v rofi >/dev/null 2>&1; then
        safe_notify "Lunar" "Rofi is required for clipboard history."
        return 1
    fi

    selection="$(cliphist list | rofi -dmenu -i -p "Clipboard" 2>/dev/null || true)"
    [[ -z "$selection" ]] && return 0

    printf '%s' "$selection" | cliphist decode | wl-copy
    safe_notify "Lunar" "Clipboard entry copied."
}

pick_wallpaper() {
    local selection=""

    if command -v zenity >/dev/null 2>&1; then
        selection="$(zenity --file-selection --title="Select Wallpaper" --file-filter="Images | *.jpg *.jpeg *.png *.webp" 2>/dev/null || true)"
    fi

    if [[ -z "$selection" ]]; then
        safe_notify "Lunar" "Wallpaper picker UI is not ready yet on the Quickshell branch."
        return 0
    fi

    "$THEME_SWITCHER" "$selection"
}

open_command_center_page() {
    local page_id="${1:-wallpapers}"

    mkdir -p "$(dirname "$COMMAND_CENTER_STATE_FILE")"
    printf 'open %s \n' "$page_id" > "$COMMAND_CENTER_STATE_FILE"
}

toggle_test_panel() {
    toggle_ui_state "test-panel"
}

toggle_command_center() {
    if [[ -f "$COMMAND_CENTER_STATE_FILE" ]]; then
        local state_line
        state_line="$(<"$COMMAND_CENTER_STATE_FILE" 2>/dev/null || true)"
        if [[ "$state_line" =~ ^open[[:space:]] ]]; then
            printf 'closed wallpapers \n' > "$COMMAND_CENTER_STATE_FILE"
            return
        fi
    fi

    open_command_center_page "wallpapers"
}

toggle_shape_gallery() {
    toggle_ui_state "shape-gallery"
}

toggle_clock_lab() {
    toggle_ui_state "clock-lab"
}

set_workspace_numbers_state() {
    local next_state="$1"
    local file_path="/tmp/lunar-workspace-numbers.state"

    case "$next_state" in
        down|up)
            printf '%s\n' "$next_state" > "$file_path"
            ;;
        *)
            safe_notify "Lunar" "Unknown workspace number state: $next_state"
            return 1
            ;;
    esac
}

toggle_ui_state() {
    local name="$1"
    local file_path="/tmp/lunar-${name}.state"
    local current_state="closed"
    local next_state="open"

    if [[ -f "$file_path" ]]; then
        current_state="$(tr -d '[:space:]' < "$file_path" 2>/dev/null || printf 'closed')"
    fi

    if [[ "$current_state" == "open" ]]; then
        next_state="closed"
    fi

    printf '%s\n' "$next_state" > "$file_path"
}

case "$ACTION" in
    wallpaper)
        open_command_center_page "wallpapers"
        ;;
    test-panel)
        toggle_test_panel
        ;;
    command-center)
        toggle_command_center
        ;;
    shape-gallery)
        toggle_shape_gallery
        ;;
    clock-lab)
        toggle_clock_lab
        ;;
    workspace-numbers-down)
        set_workspace_numbers_state down
        ;;
    workspace-numbers-up)
        set_workspace_numbers_state up
        ;;
    settings)
        open_command_center_page "settings"
        ;;
    clipboard)
        open_command_center_page "clipboard"
        ;;
    apps)
        open_command_center_page "apps"
        ;;
    sysmon)
        if [[ -n "$QS_BIN" ]]; then
            "$QS_BIN" -c lunar ipc call lunar.sysmon toggle >/dev/null 2>&1 || true
        fi
        ;;
    calculator|calc)
        if [[ -n "$QS_BIN" ]]; then
            "$QS_BIN" -c lunar ipc call lunar.calculator toggle >/dev/null 2>&1 || true
        fi
        ;;
    *)
        safe_notify "Lunar" "Unknown shell action: ${ACTION:-none}"
        exit 1
        ;;
esac
