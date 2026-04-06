#!/usr/bin/env bash

set -u

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunarhitsnaturally"
STAMP_FILE="$STATE_DIR/hyprpm-plugins.ready"
LOCK_DIR="$STATE_DIR/hyprpm-plugins.lock"
LOG_FILE="$STATE_DIR/hyprpm-plugins.log"

install_only=false
force_run=false

for arg in "$@"; do
    case "$arg" in
        --install-only)
            install_only=true
            ;;
        --force)
            force_run=true
            ;;
    esac
done

if [[ "$force_run" != "true" && -f "$STAMP_FILE" ]]; then
    exit 0
fi

if ! command -v hyprpm >/dev/null 2>&1; then
    exit 0
fi

mkdir -p "$STATE_DIR"

if ! mkdir "$LOCK_DIR" 2>/dev/null; then
    exit 0
fi

cleanup() {
    rmdir "$LOCK_DIR" 2>/dev/null || true
}

trap cleanup EXIT

run_hyprpm() {
    echo "\$ $*" >> "$LOG_FILE"
    "$@" >> "$LOG_FILE" 2>&1
}

plugin_enabled() {
    local plugin_name="$1"

    hyprpm list 2>/dev/null | awk -v plugin="$plugin_name" '
        $0 ~ ("Plugin " plugin "$") { seen=1; next }
        seen && /enabled:[[:space:]]*true/ { found=1; exit }
        seen && /enabled:[[:space:]]*false/ { exit }
        END { exit found ? 0 : 1 }
    '
}

{
    printf '=== %s ===\n' "$(date -Is)"
    printf 'install_only=%s force_run=%s\n' "$install_only" "$force_run"
} >> "$LOG_FILE"

run_hyprpm hyprpm enable "dynamic-cursors" || true
run_hyprpm hyprpm enable "hyprexpo" || true

if plugin_enabled "dynamic-cursors" && plugin_enabled "hyprexpo"; then
    touch "$STAMP_FILE"
    if [[ "$install_only" != "true" ]]; then
        run_hyprpm hyprpm reload -n || true
    fi
    exit 0
fi

run_hyprpm hyprpm update -s -f || exit 1
run_hyprpm hyprpm add "https://github.com/virtcode/hypr-dynamic-cursors" || true
run_hyprpm hyprpm add "https://github.com/hyprwm/hyprland-plugins" || true

run_hyprpm hyprpm enable "dynamic-cursors" || true
run_hyprpm hyprpm enable "hyprexpo" || true

if plugin_enabled "dynamic-cursors" && plugin_enabled "hyprexpo"; then
    touch "$STAMP_FILE"
else
    run_hyprpm hyprpm list -v || true
    exit 1
fi

if [[ "$install_only" != "true" ]]; then
    run_hyprpm hyprpm reload -n || true
fi
