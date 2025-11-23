#!/bin/bash
# Theme switcher for LunarHitsNaturally

WALLPAPER="$1"

if [ -z "$WALLPAPER" ]; then
    echo "Usage: $0 <wallpaper-path>"
    exit 1
fi

if [ ! -f "$WALLPAPER" ]; then
    echo "Error: Wallpaper not found"
    exit 1
fi

# Generate colors
matugen image "$WALLPAPER"

# Reload configs
hyprctl reload
ags quit; ags &

notify-send "Theme Updated" "Colors generated from wallpaper"
