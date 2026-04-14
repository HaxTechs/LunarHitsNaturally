#!/bin/bash

set -euo pipefail

CONFIG_NAME="${LUNAR_SHELL_CONFIG:-lunar}"
CONFIG_PATH="${LUNAR_SHELL_PATH:-}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunar"
LOG_FILE="$STATE_DIR/quickshell.log"
LOCK_FILE="/tmp/lunar/quickshell-start.lock"

resolve_shell_bin() {
    if command -v qs >/dev/null 2>&1; then
        printf '%s\n' "qs"
        return 0
    fi

    if command -v quickshell >/dev/null 2>&1; then
        printf '%s\n' "quickshell"
        return 0
    fi

    return 1
}

shell_running() {
    local shell_bin
    local output

    if ! shell_bin="$(resolve_shell_bin)"; then
        return 1
    fi

    if [[ -n "$CONFIG_PATH" ]]; then
        output="$("$shell_bin" list -p "$CONFIG_PATH" 2>/dev/null || true)"
    else
        output="$("$shell_bin" list -c "$CONFIG_NAME" 2>/dev/null || true)"
    fi

    grep -Fq "Config path:" <<<"$output"
}

start_shell() {
    local shell_bin
    local lock_fd
    local attempt

    mkdir -p "$STATE_DIR"
    mkdir -p "$(dirname "$LOCK_FILE")"
    exec {lock_fd}>"$LOCK_FILE"
    flock "$lock_fd"

    if ! shell_bin="$(resolve_shell_bin)"; then
        printf 'Quickshell is not installed. Expected `qs` or `quickshell`.\n' >&2
        return 1
    fi

    if shell_running; then
        return 0
    fi

    if [[ -n "$CONFIG_PATH" ]]; then
        nohup "$shell_bin" --daemonize --no-duplicate -p "$CONFIG_PATH" >>"$LOG_FILE" 2>&1 &
    else
        nohup "$shell_bin" --daemonize --no-duplicate -c "$CONFIG_NAME" >>"$LOG_FILE" 2>&1 &
    fi
    disown || true

    for attempt in {1..20}; do
        if shell_running; then
            return 0
        fi
        sleep 0.2
    done

    return 0
}

stop_shell() {
    local shell_bin

    if shell_bin="$(resolve_shell_bin)"; then
        if [[ -n "$CONFIG_PATH" ]]; then
            "$shell_bin" kill -p "$CONFIG_PATH" >/dev/null 2>&1 || true
        else
            "$shell_bin" kill -c "$CONFIG_NAME" >/dev/null 2>&1 || true
        fi
        return 0
    fi

    pkill -x qs >/dev/null 2>&1 || true
    pkill -x quickshell >/dev/null 2>&1 || true
}

status_shell() {
    if shell_running; then
        printf '%s\n' "running"
    else
        printf '%s\n' "stopped"
    fi
}

usage() {
    cat << EOF
Usage: $(basename "$0") [start|stop|restart|status]
EOF
}

case "${1:-start}" in
    start|ensure)
        start_shell
        ;;
    stop)
        stop_shell
        ;;
    restart)
        stop_shell
        sleep 1
        start_shell
        ;;
    status)
        status_shell
        ;;
    *)
        usage
        exit 1
        ;;
esac
