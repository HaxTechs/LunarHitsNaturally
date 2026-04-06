#!/usr/bin/env bash

set -euo pipefail

action="${1:-}"

if [[ -z "$action" ]]; then
    echo "Usage: $(basename "$0") <play-pause|play|pause|next|previous>" >&2
    exit 1
fi

normalize_bus_name() {
    local name="$1"
    if [[ "$name" == org.mpris.MediaPlayer2.* ]]; then
        printf '%s\n' "$name"
    else
        printf 'org.mpris.MediaPlayer2.%s\n' "$name"
    fi
}

find_player_bus() {
    local player=""
    local status=""

    if command -v playerctl >/dev/null 2>&1; then
        while IFS= read -r player; do
            [[ -z "$player" ]] && continue
            status="$(playerctl -p "$player" status 2>/dev/null || true)"
            if [[ "$status" == "Playing" ]]; then
                normalize_bus_name "$player"
                return 0
            fi
        done < <(playerctl -l 2>/dev/null || true)

        player="$(playerctl -l 2>/dev/null | head -n 1 || true)"
        if [[ -n "$player" ]]; then
            normalize_bus_name "$player"
            return 0
        fi
    fi

    if command -v astal-mpris >/dev/null 2>&1; then
        player="$(astal-mpris -l 2>/dev/null | head -n 1 || true)"
        if [[ -n "$player" ]]; then
            normalize_bus_name "$player"
            return 0
        fi
    fi

    gdbus call \
        --session \
        --dest org.freedesktop.DBus \
        --object-path /org/freedesktop/DBus \
        --method org.freedesktop.DBus.ListNames 2>/dev/null |
        grep -o "org\\.mpris\\.MediaPlayer2\\.[^']*" |
        head -n 1
}

bus_name="$(find_player_bus)"

if [[ -z "$bus_name" ]]; then
    exit 0
fi

case "$action" in
    play-pause)
        method="PlayPause"
        ;;
    play)
        method="Play"
        ;;
    pause)
        method="Pause"
        ;;
    next)
        method="Next"
        ;;
    previous)
        method="Previous"
        ;;
    *)
        echo "Unsupported media action: $action" >&2
        exit 1
        ;;
esac

gdbus call \
    --session \
    --dest "$bus_name" \
    --object-path /org/mpris/MediaPlayer2 \
    --method "org.mpris.MediaPlayer2.Player.${method}" >/dev/null
