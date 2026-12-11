#!/usr/bin/env bash
# ─── Lunar Smart Screenshot Engine ───────────────────────────────────────────
# Clean, ergonomic, zero-idle-memory screenshot & OCR workflow for Lunar.
# Integrates with Quickshell native floating pill, Satty, and Tesseract OCR.

set -euo pipefail

SCREENSHOTS_DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
RECORDINGS_DIR="${XDG_VIDEOS_DIR:-$HOME/Videos}/Recordings"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/lunar"

mkdir -p "$SCREENSHOTS_DIR" "$RECORDINGS_DIR" "$CACHE_DIR"

# ─── Helper: Send IPC Event to Quickshell Pill ────────────────────────────────
notify_lunar_pill() {
    local file_path="$1"
    local w="$2"
    local h="$3"
    local type="$4"

    qs -c lunar ipc call lunar.screenshot popup "{\"path\":\"$file_path\",\"width\":$w,\"height\":$h,\"type\":\"$type\"}" >/dev/null 2>&1 || true
}

notify_lunar_ocr() {
    local lines="$1"
    qs -c lunar ipc call lunar.screenshot ocrToast "{\"lines\":$lines}" >/dev/null 2>&1 || true
}

# ─── 1. Smart Snipping (Window Hover Snap OR Free Area Drag) ─────────────────
screenshot_smart() {
    # Extract visible window bounding boxes on active workspace(s) for smart-hover snapping
    local active_workspaces
    active_workspaces=$(hyprctl monitors -j 2>/dev/null | jq -c '[.[].activeWorkspace.id]' 2>/dev/null || echo "[]")

    local window_boxes=""
    if [[ "$active_workspaces" != "[]" ]]; then
        window_boxes=$(hyprctl clients -j 2>/dev/null | jq -r --argjson active "$active_workspaces" \
            '.[] | select((.hidden | not) and .workspace.id as $id | $active | contains([$id])) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' 2>/dev/null || true)
    fi

    # Run slurp with Lunar Material 3 theme colors (#7fc8ff primary, #101418 surface)
    local geom
    if [[ -n "$window_boxes" ]]; then
        geom=$(echo "$window_boxes" | slurp -d -b 101418aa -c 7fc8ffff -s 7fc8ff22 -B 7fc8ff28 -w 2 -F "Roboto Flex" 2>/dev/null || true)
    else
        geom=$(slurp -d -b 101418aa -c 7fc8ffff -s 7fc8ff22 -w 2 -F "Roboto Flex" 2>/dev/null || true)
    fi

    # User aborted with Escape or right click
    if [[ -z "$geom" ]]; then
        exit 0
    fi

    local filename="$SCREENSHOTS_DIR/lunar_$(date +%Y%m%d_%H%M%S).png"
    grim -g "$geom" "$filename"

    # Immediately prime clipboard
    wl-copy -t image/png < "$filename"

    # Extract dimensions
    local dim_str
    dim_str=$(echo "$geom" | awk '{print $2}')
    local w="${dim_str%x*}"
    local h="${dim_str#*x}"

    notify_lunar_pill "$filename" "$w" "$h" "smart"
}

# ─── 2. Active Desktop / Focused Monitor Capture ─────────────────────────────
screenshot_active() {
    local focused_mon
    focused_mon=$(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused == true) | .name' 2>/dev/null || true)

    local filename="$SCREENSHOTS_DIR/lunar_$(date +%Y%m%d_%H%M%S).png"
    sleep 0.1

    if [[ -n "$focused_mon" && "$focused_mon" != "null" ]]; then
        grim -o "$focused_mon" "$filename"
    else
        grim "$filename"
    fi

    wl-copy -t image/png < "$filename"

    local dim_info
    dim_info=$(file "$filename" 2>/dev/null | grep -o '[0-9]\+ x [0-9]\+' | head -n1 || echo "1920 x 1080")
    local w
    local h
    w=$(echo "$dim_info" | awk '{print $1}')
    h=$(echo "$dim_info" | awk '{print $3}')

    notify_lunar_pill "$filename" "${w:-1920}" "${h:-1080}" "active"
}

# ─── 3. Full Desktop Screenshot (All Monitors) ───────────────────────────────
screenshot_full() {
    local filename="$SCREENSHOTS_DIR/lunar_$(date +%Y%m%d_%H%M%S).png"
    sleep 0.1
    grim "$filename"

    wl-copy -t image/png < "$filename"

    local dim_info
    dim_info=$(file "$filename" 2>/dev/null | grep -o '[0-9]\+ x [0-9]\+' | head -n1 || echo "1920 x 1080")
    local w
    local h
    w=$(echo "$dim_info" | awk '{print $1}')
    h=$(echo "$dim_info" | awk '{print $3}')

    notify_lunar_pill "$filename" "${w:-1920}" "${h:-1080}" "full"
}

# ─── 3. Instant Smart OCR (Text Extraction) ──────────────────────────────────
screenshot_ocr() {
    # Slurp with Lunar tertiary accent (#e0b7ff)
    local geom
    geom=$(slurp -d -b 101418aa -c e0b7ffff -s e0b7ff22 -w 2 -F "Roboto Flex" 2>/dev/null || true)

    if [[ -z "$geom" ]]; then
        exit 0
    fi

    local text
    text=$(grim -g "$geom" - | tesseract stdin stdout -l eng 2>/dev/null || true)

    # Trim leading/trailing whitespace
    text=$(echo "$text" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')

    if [[ -n "$text" ]]; then
        echo -n "$text" | wl-copy
        local line_count
        line_count=$(echo "$text" | grep -c . || echo 1)
        notify_lunar_ocr "$line_count"
    else
        notify-send -a "Lunar OCR" -i "dialog-warning" "No Text Detected" "Could not extract text from the selected area." -t 2500 2>/dev/null || true
    fi
}

# ─── 4. Markup / Annotation (Satty) ──────────────────────────────────────────
screenshot_edit() {
    local active_workspaces
    active_workspaces=$(hyprctl monitors -j 2>/dev/null | jq -c '[.[].activeWorkspace.id]' 2>/dev/null || echo "[]")

    local window_boxes=""
    if [[ "$active_workspaces" != "[]" ]]; then
        window_boxes=$(hyprctl clients -j 2>/dev/null | jq -r --argjson active "$active_workspaces" \
            '.[] | select((.hidden | not) and .workspace.id as $id | $active | contains([$id])) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' 2>/dev/null || true)
    fi

    local geom
    if [[ -n "$window_boxes" ]]; then
        geom=$(echo "$window_boxes" | slurp -d -b 101418aa -c 7fc8ffff -s 7fc8ff22 -B 7fc8ff28 -w 2 -F "Roboto Flex" 2>/dev/null || true)
    else
        geom=$(slurp -d -b 101418aa -c 7fc8ffff -s 7fc8ff22 -w 2 -F "Roboto Flex" 2>/dev/null || true)
    fi

    if [[ -z "$geom" ]]; then
        exit 0
    fi

    local filename="$SCREENSHOTS_DIR/lunar_$(date +%Y%m%d_%H%M%S).png"
    grim -g "$geom" "$filename"
    wl-copy -t image/png < "$filename"

    satty -f "$filename" --output-filename "$filename" --early-exit all
}

# ─── 5. Screen Recording (wf-recorder) ────────────────────────────────────────
toggle_recording() {
    local pid_file="$CACHE_DIR/recording.pid"

    if [[ -f "$pid_file" ]] && kill -0 "$(cat "$pid_file")" 2>/dev/null; then
        kill -INT "$(cat "$pid_file")" 2>/dev/null || true
        rm -f "$pid_file"
        notify-send -a "Lunar Recording" -i "media-record" "Recording Stopped" "Video saved to $RECORDINGS_DIR" -t 3000 2>/dev/null || true
    else
        local geom
        geom=$(slurp -d -b 101418aa -c ff5555ff -s ff555522 -w 2 2>/dev/null || true)
        if [[ -z "$geom" ]]; then
            exit 0
        fi

        local outfile="$RECORDINGS_DIR/lunar_$(date +%Y%m%d_%H%M%S).mp4"
        wf-recorder -g "$geom" -f "$outfile" >/dev/null 2>&1 &
        echo $! > "$pid_file"
        notify-send -a "Lunar Recording" -i "media-record" "Recording Started" "Press SUPER + SHIFT + R to stop" -t 3000 2>/dev/null || true
    fi
}

stop_recording() {
    local pid_file="$CACHE_DIR/recording.pid"
    if [[ -f "$pid_file" ]]; then
        kill -INT "$(cat "$pid_file")" 2>/dev/null || true
        rm -f "$pid_file"
        notify-send -a "Lunar Recording" -i "media-record" "Recording Stopped" "Video saved to $RECORDINGS_DIR" -t 3000 2>/dev/null || true
    fi
}

# ─── Main Dispatcher ─────────────────────────────────────────────────────────
MODE="${1:-smart}"

case "$MODE" in
    active|current|display|monitor)
        screenshot_active
        ;;
    smart|area|"")
        screenshot_smart
        ;;
    full|all)
        screenshot_full
        ;;
    window)
        screenshot_smart # Smart mode already auto-detects and snaps windows on hover!
        ;;
    ocr|text)
        screenshot_ocr
        ;;
    edit|satty)
        screenshot_edit
        ;;
    record)
        toggle_recording
        ;;
    stop)
        stop_recording
        ;;
    *)
        echo "Usage: screenshot.sh [active|smart|full|ocr|edit|record|stop]" >&2
        exit 1
        ;;
esac
