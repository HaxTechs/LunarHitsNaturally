#!/bin/bash

set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/wireplumber"

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "[audio-doctor] missing command: $1" >&2
        exit 1
    fi
}

find_builtin_card() {
    pactl list short cards | awk '$2 ~ /^alsa_card\./ { print $2; exit }'
}

find_builtin_source() {
    pactl list short sources | awk '$2 ~ /^alsa_input\./ { print $2; exit }'
}

find_bluetooth_card() {
    pactl list short cards | awk '$2 ~ /^bluez_card\./ { print $2; exit }'
}

find_bluetooth_source() {
    pactl list short sources | awk '$2 ~ /^bluez_input\./ { print $2; exit }'
}

backup_file() {
    local file="$1"
    if [[ -f "$file" ]]; then
        cp "$file" "${file}.bak.$(date +%Y%m%d-%H%M%S)"
    fi
}

update_state_key() {
    local file="$1"
    local key="$2"
    local value="$3"
    local tmp

    mkdir -p "$(dirname "$file")"
    tmp="$(mktemp)"

    awk -v key="$key" -v value="$value" '
        BEGIN { replaced = 0 }
        index($0, key "=") == 1 {
            print key "=" value
            replaced = 1
            next
        }
        { print }
        END {
            if (!replaced) {
                print key "=" value
            }
        }
    ' "$file" 2>/dev/null >"$tmp" || {
        printf '%s\n%s=%s\n' "[default-state]" "$key" "$value" >"$tmp"
    }

    mv "$tmp" "$file"
}

repair_wireplumber_state() {
    local card="$1"
    local source="$2"
    local profile_file="$STATE_DIR/default-profile"
    local nodes_file="$STATE_DIR/default-nodes"

    backup_file "$profile_file"
    backup_file "$nodes_file"

    if [[ ! -f "$profile_file" ]]; then
        printf '[default-profile]\n' >"$profile_file"
    fi

    if [[ ! -f "$nodes_file" ]]; then
        printf '[default-nodes]\n' >"$nodes_file"
    fi

    update_state_key "$profile_file" "$card" "output:analog-stereo+input:analog-stereo"
    update_state_key "$nodes_file" "default.configured.audio.source" "$source"
}

repair_builtin_audio() {
    local card
    local source

    card="$(find_builtin_card)"
    if [[ -z "$card" ]]; then
        echo "[audio-doctor] no built-in ALSA card found" >&2
        exit 1
    fi

    pactl set-card-profile "$card" "output:analog-stereo+input:analog-stereo"
    sleep 1

    source="$(find_builtin_source)"
    if [[ -z "$source" ]]; then
        echo "[audio-doctor] duplex profile applied, but no ALSA input node appeared" >&2
        exit 1
    fi

    pactl set-default-source "$source"
    repair_wireplumber_state "$card" "$source"

    echo "[audio-doctor] built-in audio repaired"
    echo "[audio-doctor] active source: $source"
}

set_bluetooth_mode() {
    local profile="$1"
    local card
    local source

    card="$(find_bluetooth_card)"
    if [[ -z "$card" ]]; then
        echo "[audio-doctor] no bluetooth audio card found" >&2
        exit 1
    fi

    pactl set-card-profile "$card" "$profile"
    sleep 1

    if [[ "$profile" == "headset-head-unit" ]]; then
        source="$(find_bluetooth_source)"
        if [[ -n "$source" ]]; then
            pactl set-default-source "$source"
            echo "[audio-doctor] bluetooth headset mic mode enabled: $source"
        else
            echo "[audio-doctor] headset profile enabled, but no bluetooth source appeared" >&2
            exit 1
        fi
    else
        repair_builtin_audio
        echo "[audio-doctor] bluetooth hi-fi playback restored"
    fi
}

show_status() {
    wpctl status
    echo
    pactl info | sed -n '/Default Sink/p;/Default Source/p'
}

main() {
    require_cmd pactl
    require_cmd wpctl

    case "${1:-status}" in
        repair)
            repair_builtin_audio
            ;;
        bt-mic)
            set_bluetooth_mode "headset-head-unit"
            ;;
        bt-hifi)
            set_bluetooth_mode "a2dp-sink"
            ;;
        status)
            show_status
            ;;
        *)
            cat <<'EOF'
Usage: audio-doctor.sh [command]

Commands:
  status   Show current PipeWire devices and defaults
  repair   Restore built-in audio duplex profile and default source
  bt-mic   Switch the current bluetooth headset to headset mic mode
  bt-hifi  Switch the current bluetooth headset back to hi-fi playback mode
EOF
            exit 1
            ;;
    esac
}

main "$@"
