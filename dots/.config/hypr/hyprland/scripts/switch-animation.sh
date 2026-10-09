#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-cycle}"
STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/hypr/active_anim"

case "$ACTION" in
    cycle)
        hyprctl eval "anim_cycle()" >/dev/null 2>&1 || true
        ;;
    set)
        PRESET="${2:-silk}"
        hyprctl eval "anim_set('${PRESET}')" >/dev/null 2>&1 || true
        ;;
    get)
        if [[ -f "$STATE_FILE" ]]; then
            cat "$STATE_FILE" | tr -d '[:space:]'
        else
            echo "silk"
        fi
        ;;
    *)
        echo "Usage: switch-animation.sh [cycle|set <preset_id>|get]" >&2
        exit 1
        ;;
esac
