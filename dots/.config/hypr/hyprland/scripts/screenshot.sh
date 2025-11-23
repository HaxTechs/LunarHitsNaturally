#!/bin/bash
# LunarHitsNaturally Screenshot Utility
# Supports area, full screen, window, and recording

set -e

# Configuration
SCREENSHOTS_DIR="$HOME/Pictures/Screenshots"
RECORDINGS_DIR="$HOME/Videos/Recordings"
TEMP_DIR="/tmp/lunar-screenshot"
CACHE_DIR="$HOME/.cache/lunar"

# Create directories
mkdir -p "$SCREENSHOTS_DIR"
mkdir -p "$RECORDINGS_DIR"
mkdir -p "$TEMP_DIR"
mkdir -p "$CACHE_DIR"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Logging
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

# Check dependencies
check_dependencies() {
    local missing=()
    
    case "$1" in
        screenshot)
            for cmd in grim slurp wl-copy notify-send; do
                if ! command -v "$cmd" &> /dev/null; then
                    missing+=("$cmd")
                fi
            done
            ;;
        record)
            for cmd in wf-recorder slurp notify-send; do
                if ! command -v "$cmd" &> /dev/null; then
                    missing+=("$cmd")
                fi
            done
            ;;
        edit)
            if ! command -v swappy &> /dev/null; then
                missing+=("swappy")
            fi
            ;;
    esac
    
    if [ ${#missing[@]} -ne 0 ]; then
        log_error "Missing dependencies: ${missing[*]}"
    fi
}

# Generate filename with timestamp
generate_filename() {
    local type="$1"
    local timestamp=$(date +%Y%m%d_%H%M%S)
    
    case "$type" in
        screenshot)
            echo "${SCREENSHOTS_DIR}/lunar_${timestamp}.png"
            ;;
        recording)
            echo "${RECORDINGS_DIR}/lunar_${timestamp}.mp4"
            ;;
        gif)
            echo "${RECORDINGS_DIR}/lunar_${timestamp}.gif"
            ;;
    esac
}

# Get active window geometry
get_active_window() {
    local window=$(hyprctl activewindow -j)
    local x=$(echo "$window" | jq -r '.at[0]')
    local y=$(echo "$window" | jq -r '.at[1]')
    local width=$(echo "$window" | jq -r '.size[0]')
    local height=$(echo "$window" | jq -r '.size[1]')
    
    echo "${x},${y} ${width}x${height}"
}

# Copy to clipboard and show notification
copy_and_notify() {
    local file="$1"
    local type="$2"
    
    # Copy to clipboard
    if [ "$type" = "screenshot" ]; then
        wl-copy < "$file"
        local clipboard_text="📋 Copied to clipboard"
    else
        local clipboard_text=""
    fi
    
    # Get file size
    local size=$(du -h "$file" | cut -f1)
    
    # Send notification with actions
    notify-send \
        --app-name="Lunar Screenshot" \
        --icon="$file" \
        --urgency=normal \
        --expire-time=5000 \
        --action="default=Open" \
        --action="edit=Edit" \
        --action="delete=Delete" \
        "📸 Screenshot Saved" \
        "$clipboard_text\n📁 $(basename "$file") ($size)"
}

# Screenshot: Area selection
screenshot_area() {
    check_dependencies screenshot
    
    log_info "Select area to capture..."
    
    local geometry=$(slurp -d -b 1e1e2e66 -c 8aadf4ff -s 00000000 -w 2)
    
    if [ -z "$geometry" ]; then
        log_error "Selection cancelled"
    fi
    
    local filename=$(generate_filename screenshot)
    
    grim -g "$geometry" "$filename"
    
    copy_and_notify "$filename" "screenshot"
    log_success "Screenshot saved: $(basename "$filename")"
}

# Screenshot: Full screen
screenshot_full() {
    check_dependencies screenshot
    
    log_info "Capturing full screen..."
    
    local filename=$(generate_filename screenshot)
    
    # Add slight delay for animations to finish
    sleep 0.1
    grim "$filename"
    
    copy_and_notify "$filename" "screenshot"
    log_success "Screenshot saved: $(basename "$filename")"
}

# Screenshot: Active window
screenshot_window() {
    check_dependencies screenshot
    
    log_info "Capturing active window..."
    
    local geometry=$(get_active_window)
    local filename=$(generate_filename screenshot)
    
    if [ -z "$geometry" ]; then
        log_error "No active window found"
    fi
    
    grim -g "$geometry" "$filename"
    
    copy_and_notify "$filename" "screenshot"
    log_success "Screenshot saved: $(basename "$filename")"
}

# Screenshot: Output (monitor)
screenshot_output() {
    check_dependencies screenshot
    
    local outputs=$(hyprctl monitors -j | jq -r '.[].name')
    local output_count=$(echo "$outputs" | wc -l)
    
    if [ "$output_count" -eq 1 ]; then
        # Single monitor, just capture it
        local output=$(echo "$outputs" | head -n1)
    else
        # Multiple monitors, let user choose
        log_info "Select monitor to capture..."
        local output=$(echo "$outputs" | rofi -dmenu -p "Monitor" || echo "")
        
        if [ -z "$output" ]; then
            log_error "No monitor selected"
        fi
    fi
    
    local filename=$(generate_filename screenshot)
    
    grim -o "$output" "$filename"
    
    copy_and_notify "$filename" "screenshot"
    log_success "Screenshot saved: $(basename "$filename")"
}

# Screenshot: Edit with Swappy
screenshot_edit() {
    check_dependencies screenshot
    check_dependencies edit
    
    log_info "Select area to capture and edit..."
    
    local geometry=$(slurp -d -b 1e1e2e66 -c 8aadf4ff -s 00000000 -w 2)
    
    if [ -z "$geometry" ]; then
        log_error "Selection cancelled"
    fi
    
    local temp_file="$TEMP_DIR/screenshot_edit.png"
    
    grim -g "$geometry" "$temp_file"
    
    # Open in Swappy for editing
    swappy -f "$temp_file" -o "$SCREENSHOTS_DIR"
    
    # Find the edited file (Swappy saves with timestamp)
    local edited_file=$(ls -t "$SCREENSHOTS_DIR"/*.png | head -n1)
    
    if [ -f "$edited_file" ]; then
        copy_and_notify "$edited_file" "screenshot"
        log_success "Edited screenshot saved: $(basename "$edited_file")"
    fi
    
    # Cleanup
    rm -f "$temp_file"
}

# Screen recording: Start/Stop
toggle_recording() {
    check_dependencies record
    
    local pid_file="$CACHE_DIR/recording.pid"
    
    # Check if already recording
    if [ -f "$pid_file" ]; then
        # Stop recording
        local pid=$(cat "$pid_file")
        
        if kill -INT "$pid" 2>/dev/null; then
            log_success "Recording stopped"
            rm -f "$pid_file"
            
            # Find the most recent recording
            local recording=$(ls -t "$RECORDINGS_DIR"/*.mp4 | head -n1)
            
            if [ -f "$recording" ]; then
                local size=$(du -h "$recording" | cut -f1)
                notify-send \
                    --app-name="Lunar Recording" \
                    --urgency=normal \
                    --expire-time=5000 \
                    "🎥 Recording Saved" \
                    "📁 $(basename "$recording") ($size)"
            fi
        else
            log_error "Failed to stop recording"
            rm -f "$pid_file"
        fi
    else
        # Start recording
        log_info "Select area to record..."
        
        local geometry=$(slurp -d -b 1e1e2e66 -c 8aadf4ff -s 00000000 -w 2)
        
        if [ -z "$geometry" ]; then
            log_error "Selection cancelled"
        fi
        
        local filename=$(generate_filename recording)
        
        # Start wf-recorder in background
        wf-recorder -g "$geometry" -f "$filename" &
        local pid=$!
        echo "$pid" > "$pid_file"
        
        notify-send \
            --app-name="Lunar Recording" \
            --urgency=normal \
            --expire-time=3000 \
            "🎥 Recording Started" \
            "Press keybind again to stop"
        
        log_success "Recording started (PID: $pid)"
    fi
}

# Screen recording: Full screen
record_fullscreen() {
    check_dependencies record
    
    local pid_file="$CACHE_DIR/recording.pid"
    
    if [ -f "$pid_file" ]; then
        log_error "Recording already in progress"
    fi
    
    local filename=$(generate_filename recording)
    
    notify-send \
        --app-name="Lunar Recording" \
        --urgency=normal \
        --expire-time=3000 \
        "🎥 Recording Started" \
        "Full screen recording in progress"
    
    wf-recorder -f "$filename" &
    local pid=$!
    echo "$pid" > "$pid_file"
    
    log_success "Full screen recording started (PID: $pid)"
}

# Convert recording to GIF
convert_to_gif() {
    check_dependencies record
    
    if ! command -v ffmpeg &> /dev/null; then
        log_error "ffmpeg not installed (required for GIF conversion)"
    fi
    
    local mp4_file="$1"
    
    if [ -z "$mp4_file" ] || [ ! -f "$mp4_file" ]; then
        # Select from recordings directory
        mp4_file=$(ls -t "$RECORDINGS_DIR"/*.mp4 | head -n1)
        
        if [ -z "$mp4_file" ]; then
            log_error "No recordings found"
        fi
    fi
    
    local gif_file="${mp4_file%.mp4}.gif"
    
    log_info "Converting to GIF..."
    
    # Convert with decent quality and compression
    ffmpeg -i "$mp4_file" \
        -vf "fps=15,scale=720:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" \
        -loop 0 \
        "$gif_file" \
        -y \
        2>/dev/null
    
    if [ -f "$gif_file" ]; then
        local size=$(du -h "$gif_file" | cut -f1)
        notify-send \
            --app-name="Lunar Recording" \
            --urgency=normal \
            --expire-time=5000 \
            "🎨 GIF Created" \
            "📁 $(basename "$gif_file") ($size)"
        
        log_success "GIF saved: $(basename "$gif_file")"
    else
        log_error "GIF conversion failed"
    fi
}

# Show usage
show_usage() {
    cat << EOF
Usage: $(basename "$0") [MODE]

Screenshot and screen recording utility for LunarHitsNaturally.

MODES:
    area               Capture selected area (default)
    full               Capture full screen
    window             Capture active window
    output             Capture specific monitor
    edit               Capture and edit with Swappy
    
    record             Toggle area recording (start/stop)
    record-full        Record full screen
    stop               Stop recording
    gif [file]         Convert recording to GIF

EXAMPLES:
    $(basename "$0") area
    $(basename "$0") full
    $(basename "$0") record
    $(basename "$0") gif ~/Videos/Recordings/lunar_20240101_120000.mp4

KEYBINDINGS (add to Hyprland config):
    bind = , Print, exec, $(realpath "$0") full
    bind = SHIFT, Print, exec, $(realpath "$0") area
    bind = CTRL, Print, exec, $(realpath "$0") window
    bind = ALT, Print, exec, $(realpath "$0") edit
    bind = SUPER, Print, exec, $(realpath "$0") record

EOF
}

# Main function
main() {
    local mode="${1:-area}"
    
    case "$mode" in
        area)
            screenshot_area
            ;;
        full)
            screenshot_full
            ;;
        window)
            screenshot_window
            ;;
        output|monitor)
            screenshot_output
            ;;
        edit|swappy)
            screenshot_edit
            ;;
        record|toggle)
            toggle_recording
            ;;
        record-full)
            record_fullscreen
            ;;
        stop)
            toggle_recording  # Will stop if recording
            ;;
        gif)
            convert_to_gif "$2"
            ;;
        -h|--help|help)
            show_usage
            exit 0
            ;;
        *)
            log_error "Unknown mode: $mode. Use -h for help."
            ;;
    esac
}

# Run main function
main "$@"