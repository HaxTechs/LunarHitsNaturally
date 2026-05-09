#!/usr/bin/env bash

set -u

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunarhitsnaturally"
STAMP_FILE="$STATE_DIR/hyprpm-plugins.ready"
LOCK_DIR="$STATE_DIR/hyprpm-plugins.lock"
LOG_FILE="$STATE_DIR/hyprpm-plugins.log"
HYPRPM_USER_CACHE="/var/cache/hyprpm/$USER"
HYPRPM_STATE_FILE="${HYPRPM_USER_CACHE}/state.toml"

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

cache_writable() {
    [[ -d "$HYPRPM_USER_CACHE" && -w "$HYPRPM_USER_CACHE" && -f "$HYPRPM_STATE_FILE" && -w "$HYPRPM_STATE_FILE" ]]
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

reload_plugins() {
    if [[ "$install_only" != "true" ]]; then
        run_hyprpm hyprpm reload -n || true
    fi
}

ensure_plugin_enabled() {
    local plugin_name="$1"
    run_hyprpm hyprpm enable "$plugin_name" || true
    plugin_enabled "$plugin_name"
}

if [[ "$force_run" != "true" && -f "$STAMP_FILE" ]]; then
    {
        printf '=== %s ===\n' "$(date -Is)"
        printf 'install_only=%s force_run=%s\n' "$install_only" "$force_run"
        printf 'stamp-hit=1\n'
        if ! cache_writable; then
            printf 'hyprpm-cache-writable=0\n'
            printf 'expected-cache=%s\n' "$HYPRPM_USER_CACHE"
            printf 'expected-state=%s\n' "$HYPRPM_STATE_FILE"
            printf 'hint=run sudo mkdir -p %q && sudo chown -R %q:%q %q\n' \
                "$HYPRPM_USER_CACHE" "$USER" "$USER" "$HYPRPM_USER_CACHE"
        fi
    } >> "$LOG_FILE"
    reload_plugins
    exit 0
fi

{
    printf '=== %s ===\n' "$(date -Is)"
    printf 'install_only=%s force_run=%s\n' "$install_only" "$force_run"
} >> "$LOG_FILE"

if ! cache_writable; then
    {
        printf 'hyprpm-cache-writable=0\n'
        printf 'expected-cache=%s\n' "$HYPRPM_USER_CACHE"
        printf 'expected-state=%s\n' "$HYPRPM_STATE_FILE"
        printf 'hint=run sudo mkdir -p %q && sudo chown -R %q:%q %q\n' \
            "$HYPRPM_USER_CACHE" "$USER" "$USER" "$HYPRPM_USER_CACHE"
    } >> "$LOG_FILE"
    exit 1
fi

ensure_plugin_enabled "dynamic-cursors" || true
ensure_plugin_enabled "hyprexpo" || true
ensure_plugin_enabled "hyprglass" || true

if plugin_enabled "dynamic-cursors" && plugin_enabled "hyprexpo" && plugin_enabled "hyprglass"; then
    touch "$STAMP_FILE"
    reload_plugins
    exit 0
fi

run_hyprpm hyprpm update -s -f || exit 1
run_hyprpm hyprpm add "https://github.com/virtcode/hypr-dynamic-cursors" || true
run_hyprpm hyprpm add "https://github.com/hyprwm/hyprland-plugins" || true
run_hyprpm hyprpm add "https://github.com/hyprnux/hyprglass" || true

ensure_plugin_enabled "dynamic-cursors" || true
ensure_plugin_enabled "hyprexpo" || true
ensure_plugin_enabled "hyprglass" || true

if plugin_enabled "dynamic-cursors" && plugin_enabled "hyprexpo" && plugin_enabled "hyprglass"; then
    touch "$STAMP_FILE"
else
    run_hyprpm hyprpm list -v || true
    exit 1
fi

reload_plugins
