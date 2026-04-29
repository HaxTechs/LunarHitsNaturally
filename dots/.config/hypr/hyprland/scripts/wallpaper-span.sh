#!/usr/bin/env bash

set -euo pipefail

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/lunar"
SPAN_CACHE_DIR="$CACHE_DIR/span-cache"

ensure_cache_dirs() {
    mkdir -p "$CACHE_DIR" "$SPAN_CACHE_DIR"
}

get_image_dimensions() {
    local image="$1"

    if command -v magick >/dev/null 2>&1; then
        magick identify -format "%w %h" "$image" 2>/dev/null
        return 0
    fi

    if command -v identify >/dev/null 2>&1; then
        identify -format "%w %h" "$image" 2>/dev/null
        return 0
    fi

    return 1
}

get_cursor_position() {
    if command -v hyprctl >/dev/null 2>&1; then
        local cursor_info x y resolution screen_width screen_height norm_x norm_y
        cursor_info="$(hyprctl cursorpos)"
        x="$(echo "$cursor_info" | awk '{print $1}' | tr -d ',')"
        y="$(echo "$cursor_info" | awk '{print $2}')"
        resolution="$(hyprctl monitors -j | jq -r '.[0] | "\(.width)x\(.height)"')"
        screen_width="$(echo "$resolution" | cut -d'x' -f1)"
        screen_height="$(echo "$resolution" | cut -d'x' -f2)"
        norm_x="$(echo "scale=2; $x / $screen_width" | bc)"
        norm_y="$(echo "scale=2; $y / $screen_height" | bc)"
        echo "$norm_x,$norm_y"
    else
        echo "0.5,0.5"
    fi
}

apply_with_transition() {
    local image="$1"
    local outputs="$2"
    local transition="$3"
    local duration="$4"
    local -a base_cmd=(awww img "$image")

    if [[ -n "$outputs" ]]; then
        base_cmd+=(--outputs "$outputs")
    fi

    case "$transition" in
        wave)
            "${base_cmd[@]}" \
                --transition-type wave \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-angle 30 \
                --transition-step 90
            ;;
        grow)
            "${base_cmd[@]}" \
                --transition-type grow \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-pos "$(get_cursor_position)"
            ;;
        outer)
            "${base_cmd[@]}" \
                --transition-type outer \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-pos "0.5,0.5"
            ;;
        fade)
            "${base_cmd[@]}" \
                --transition-type fade \
                --transition-duration "$duration" \
                --transition-fps 60
            ;;
        wipe)
            "${base_cmd[@]}" \
                --transition-type wipe \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-angle 45
            ;;
        *)
            "${base_cmd[@]}" \
                --transition-type simple \
                --transition-duration "$duration" \
                --transition-fps 60
            ;;
    esac
}

get_spannable_monitor_layout() {
    local python_script
    python_script="$(cat <<'PY'
import json
import sys

try:
    monitors = json.load(sys.stdin)
except Exception:
    sys.exit(1)

usable = []
for monitor in monitors:
    if monitor.get("disabled"):
        continue
    if monitor.get("mirrorOf") not in (None, "", "none"):
        continue
    if float(monitor.get("scale", 1.0)) != 1.0:
        continue
    if int(monitor.get("transform", 0)) != 0:
        continue

    usable.append({
        "name": monitor["name"],
        "width": int(monitor["width"]),
        "height": int(monitor["height"]),
        "x": int(monitor["x"]),
        "y": int(monitor["y"]),
    })

if len(usable) != 2:
    sys.exit(1)

usable.sort(key=lambda monitor: monitor["x"])
left, right = usable

if left["y"] != right["y"]:
    sys.exit(1)
if left["height"] != right["height"]:
    sys.exit(1)
if left["x"] + left["width"] != right["x"]:
    sys.exit(1)

print(f"{left['width'] + right['width']} {left['height']}")
for monitor in usable:
    print(f"{monitor['name']}|{monitor['width']}|{monitor['height']}|{monitor['x']}|{monitor['y']}")
PY
)"

    hyprctl -j monitors | python3 -c "$python_script"
}

prepare_spanned_wallpaper_parts() {
    local wallpaper="$1"
    shift
    local monitor_lines=("$@")
    local wallpaper_mtime cache_key cache_prefix offset width height output_name x y

    wallpaper_mtime="$(stat -c %Y "$wallpaper" 2>/dev/null || stat -f %m "$wallpaper" 2>/dev/null || echo 0)"
    cache_key="$(printf '%s\n%s\n%s\n' "$wallpaper" "$wallpaper_mtime" "${monitor_lines[*]}" | md5sum | awk '{print $1}')"
    cache_prefix="$SPAN_CACHE_DIR/$cache_key"

    if [[ ! -f "${cache_prefix}.ready" ]]; then
        rm -f "${cache_prefix}"-*.png "${cache_prefix}.ready"
        offset=0

        for monitor_line in "${monitor_lines[@]}"; do
            IFS='|' read -r output_name width height x y <<< "$monitor_line"
            magick "$wallpaper" -crop "${width}x${height}+${offset}+0" +repage "${cache_prefix}-${output_name}.png"
            offset=$((offset + width))
        done

        touch "${cache_prefix}.ready"
    fi

    printf '%s\n' "$cache_prefix"
}

apply_spanned_wallpaper() {
    local wallpaper="$1"
    local transition="$2"
    local duration="$3"
    local dimensions image_width image_height
    local -a layout_lines=()
    local total_width total_height
    local cache_prefix monitor_line output_name split_image width height x y

    command -v awww >/dev/null 2>&1 || { echo "awww is required" >&2; exit 2; }
    command -v hyprctl >/dev/null 2>&1 || exit 1
    command -v python3 >/dev/null 2>&1 || exit 1
    command -v magick >/dev/null 2>&1 || command -v identify >/dev/null 2>&1 || { echo "imagemagick identify support is required" >&2; exit 2; }

    dimensions="$(get_image_dimensions "$wallpaper")" || exit 1
    read -r image_width image_height <<< "$dimensions"
    [[ -n "$image_width" && -n "$image_height" ]] || exit 1

    mapfile -t layout_lines < <(get_spannable_monitor_layout) || exit 1
    [[ ${#layout_lines[@]} -ge 3 ]] || exit 1

    read -r total_width total_height <<< "${layout_lines[0]}"
    layout_lines=("${layout_lines[@]:1}")

    if [[ "$image_width" -ne "$total_width" || "$image_height" -ne "$total_height" ]]; then
        exit 1
    fi

    ensure_cache_dirs
    cache_prefix="$(prepare_spanned_wallpaper_parts "$wallpaper" "${layout_lines[@]}")"

    for monitor_line in "${layout_lines[@]}"; do
        IFS='|' read -r output_name width height x y <<< "$monitor_line"
        split_image="${cache_prefix}-${output_name}.png"
        [[ -f "$split_image" ]] || { echo "missing generated split for output $output_name" >&2; exit 2; }
        apply_with_transition "$split_image" "$output_name" "$transition" "$duration"
    done
}

main() {
    local command="${1:-}"

    case "$command" in
        apply)
            local wallpaper="${2:-}"
            local transition="${3:-wave}"
            local duration="${4:-2}"
            [[ -n "$wallpaper" && -f "$wallpaper" ]] || exit 1
            apply_spanned_wallpaper "$wallpaper" "$transition" "$duration"
            ;;
        probe)
            local wallpaper="${2:-}"
            local dimensions image_width image_height
            local -a layout_lines=()
            local total_width total_height

            [[ -n "$wallpaper" && -f "$wallpaper" ]] || exit 1
            dimensions="$(get_image_dimensions "$wallpaper")" || exit 1
            read -r image_width image_height <<< "$dimensions"
            mapfile -t layout_lines < <(get_spannable_monitor_layout) || exit 1
            [[ ${#layout_lines[@]} -ge 3 ]] || exit 1
            read -r total_width total_height <<< "${layout_lines[0]}"

            if [[ "$image_width" -eq "$total_width" && "$image_height" -eq "$total_height" ]]; then
                printf 'span-ready %sx%s\n' "$image_width" "$image_height"
                exit 0
            fi

            exit 1
            ;;
        *)
            echo "usage: $(basename "$0") apply <wallpaper> [transition] [duration]" >&2
            echo "       $(basename "$0") probe <wallpaper>" >&2
            exit 2
            ;;
    esac
}

main "$@"
