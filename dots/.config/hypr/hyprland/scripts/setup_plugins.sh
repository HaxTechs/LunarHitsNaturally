#!/usr/bin/env bash

set -u

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunarhitsnaturally"
STAMP_FILE="$STATE_DIR/hyprpm-plugins.ready"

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

plugin_enabled() {
    local plugin_name="$1"

    hyprpm list 2>/dev/null | awk -v plugin="$plugin_name" '
        $0 ~ ("Plugin " plugin "$") { seen=1; next }
        seen && /enabled:[[:space:]]*true/ { found=1; exit }
        seen && /enabled:[[:space:]]*false/ { exit }
        END { exit found ? 0 : 1 }
    '
}

hyprpm add "https://github.com/virtcode/hypr-dynamic-cursors" >/dev/null 2>&1 || true
hyprpm add "https://github.com/hyprwm/hyprland-plugins" >/dev/null 2>&1 || true
hyprpm update >/dev/null 2>&1 || true

hyprpm enable "dynamic-cursors" >/dev/null 2>&1 || true
hyprpm enable "hyprexpo" >/dev/null 2>&1 || true

if plugin_enabled "dynamic-cursors" && plugin_enabled "hyprexpo"; then
    touch "$STAMP_FILE"
else
    exit 1
fi

if [[ "$install_only" != "true" ]]; then
    hyprpm reload -n >/dev/null 2>&1 || true
fi
