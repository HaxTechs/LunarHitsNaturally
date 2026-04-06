#!/bin/bash

set -euo pipefail

ACTION="${1:-}"
ROFI_LAUNCHER="$HOME/.config/rofi/launchers/styles/launcher.sh"
LAUNCH_FIRST_AVAILABLE="$HOME/.config/hypr/hyprland/scripts/launch_first_available.sh"
THEME_SWITCHER="$HOME/.config/hypr/hyprland/scripts/theme-switcher.sh"

pick_clipboard_entry() {
    local selection

    if ! command -v cliphist >/dev/null 2>&1; then
        notify-send "Lunar" "cliphist is not installed yet."
        return 1
    fi

    if ! command -v rofi >/dev/null 2>&1; then
        notify-send "Lunar" "Rofi is required for clipboard history."
        return 1
    fi

    selection="$(cliphist list | rofi -dmenu -i -p "Clipboard" 2>/dev/null || true)"
    [[ -z "$selection" ]] && return 0

    printf '%s' "$selection" | cliphist decode | wl-copy
    notify-send "Lunar" "Clipboard entry copied."
}

pick_wallpaper() {
    local selection=""

    if command -v zenity >/dev/null 2>&1; then
        selection="$(zenity --file-selection --title="Select Wallpaper" --file-filter="Images | *.jpg *.jpeg *.png *.webp" 2>/dev/null || true)"
    fi

    if [[ -z "$selection" ]]; then
        notify-send "Lunar" "Wallpaper picker UI is not ready yet on the Quickshell branch."
        return 0
    fi

    "$THEME_SWITCHER" "$selection"
}

case "$ACTION" in
    wallpaper)
        pick_wallpaper
        ;;
    settings)
        exec "$LAUNCH_FIRST_AVAILABLE" "gnome-control-center" "systemsettings"
        ;;
    clipboard)
        pick_clipboard_entry
        ;;
    apps)
        exec "$ROFI_LAUNCHER"
        ;;
    *)
        notify-send "Lunar" "Unknown shell action: ${ACTION:-none}"
        exit 1
        ;;
esac
