#!/bin/bash

set -euo pipefail

CONFIG_PATH="${LUNAR_SHELL_PATH:-}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunar"
LOG_FILE="$STATE_DIR/quickshell.log"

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
    pgrep -x qs >/dev/null 2>&1 || pgrep -x quickshell >/dev/null 2>&1
}

start_shell() {
    local shell_bin

    if shell_running; then
        return 0
    fi

    if ! shell_bin="$(resolve_shell_bin)"; then
        printf 'Quickshell is not installed. Expected `qs` or `quickshell`.\n' >&2
        return 1
    fi

    mkdir -p "$STATE_DIR"
    if [[ -n "$CONFIG_PATH" ]]; then
        nohup "$shell_bin" --daemonize --no-duplicate -p "$CONFIG_PATH" >>"$LOG_FILE" 2>&1 &
    else
        nohup "$shell_bin" --daemonize --no-duplicate >>"$LOG_FILE" 2>&1 &
    fi
    disown || true
}

stop_shell() {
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
