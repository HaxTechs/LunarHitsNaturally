#!/usr/bin/env bash
# ─── Lunar Layout Switcher Helper ─────────────────────────────────────────────
# Allows changing, cycling, or reading the active Hyprland layout.

ACTION="${1:-cycle}"
STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/hypr/active_layout"

case "$ACTION" in
    cycle)
        hyprctl eval "layout_cycle()" >/dev/null 2>&1 || true
        ;;
    get)
        if [ -f "$STATE_FILE" ]; then
            cat "$STATE_FILE"
        else
            hyprctl getoption general:layout -j 2>/dev/null | grep -oP '(?<="str": ")[^"]*' || echo "dwindle"
        fi
        ;;
    list)
        echo "dwindle"
        echo "master"
        echo "scrolling"
        echo "monocle"
        echo "lua:columns"
        echo "lua:grid"
        ;;
    *)
        # Set specific layout
        hyprctl eval "layout_set('$ACTION')" >/dev/null 2>&1 || true
        ;;
esac
