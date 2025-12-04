#!/bin/bash
# SWWW Wallpaper Manager

set -e

WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
CACHE_DIR="$HOME/.cache/lunar"
CURRENT_WALLPAPER="$CACHE_DIR/current-wallpaper"

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

# Initialize SWWW daemon if not running
init_swww() {
    if ! pgrep -x swww-daemon > /dev/null; then
        log_info "Starting SWWW daemon..."
        swww-daemon --format xrgb &
        sleep 1
    fi
    
    # Query to ensure daemon is ready
    if swww query &>/dev/null; then
        log_success "SWWW daemon ready"
        return 0
    else
        log_error "Failed to start SWWW daemon"
    fi
}

# Set wallpaper with transition effect
set_wallpaper() {
    local wallpaper="$1"
    local transition="${2:-wave}"
    local duration="${3:-2}"
    
    if [ ! -f "$wallpaper" ]; then
        log_error "Wallpaper not found: $wallpaper"
    fi
    
    log_info "Setting wallpaper with $transition transition..."
    
    case "$transition" in
        wave)
            swww img "$wallpaper" \
                --transition-type wave \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-angle 30 \
                --transition-step 90
            ;;
        grow)
            swww img "$wallpaper" \
                --transition-type grow \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-pos "$(get_cursor_position)"
            ;;
        outer)
            swww img "$wallpaper" \
                --transition-type outer \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-pos "0.5,0.5"
            ;;
        fade)
            swww img "$wallpaper" \
                --transition-type fade \
                --transition-duration "$duration" \
                --transition-fps 60
            ;;
        wipe)
            swww img "$wallpaper" \
                --transition-type wipe \
                --transition-duration "$duration" \
                --transition-fps 60 \
                --transition-angle 45
            ;;
        slide)
            swww img "$wallpaper" \
                --transition-type slide \
                --transition-duration "$duration" \
                --transition-fps 60
            ;;
        random)
            local transitions=(wave grow outer fade wipe slide)
            local random_transition=${transitions[$RANDOM % ${#transitions[@]}]}
            set_wallpaper "$wallpaper" "$random_transition" "$duration"
            return
            ;;
        *)
            swww img "$wallpaper" \
                --transition-type simple \
                --transition-duration "$duration" \
                --transition-fps 60
            ;;
    esac
    
    # Save current wallpaper
    echo "$wallpaper" > "$CURRENT_WALLPAPER"
    log_success "Wallpaper set: $(basename "$wallpaper")"
}

# Get cursor position for grow transition
get_cursor_position() {
    # Get cursor coordinates
    if command -v hyprctl &> /dev/null; then
        local cursor_info=$(hyprctl cursorpos)
        local x=$(echo "$cursor_info" | awk '{print $1}' | tr -d ',')
        local y=$(echo "$cursor_info" | awk '{print $2}')
        
        # Get screen resolution
        local resolution=$(hyprctl monitors -j | jq -r '.[0] | "\(.width)x\(.height)"')
        local screen_width=$(echo "$resolution" | cut -d'x' -f1)
        local screen_height=$(echo "$resolution" | cut -d'x' -f2)
        
        # Calculate normalized position (0.0 to 1.0)
        local norm_x=$(echo "scale=2; $x / $screen_width" | bc)
        local norm_y=$(echo "scale=2; $y / $screen_height" | bc)
        
        echo "$norm_x,$norm_y"
    else
        echo "0.5,0.5"  # Center fallback
    fi
}

# Clear wallpaper (set to solid color)
clear_wallpaper() {
    local color="${1:-#1e1e2e}"
    
    log_info "Clearing wallpaper..."
    swww clear "$color"
    log_success "Wallpaper cleared"
}

# Cycle through wallpapers in directory
cycle_wallpapers() {
    local current=$(cat "$CURRENT_WALLPAPER" 2>/dev/null || echo "")
    local wallpapers=($(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort))
    
    if [ ${#wallpapers[@]} -eq 0 ]; then
        log_error "No wallpapers found in $WALLPAPER_DIR"
    fi
    
    # Find current index
    local current_index=-1
    for i in "${!wallpapers[@]}"; do
        if [ "${wallpapers[$i]}" = "$current" ]; then
            current_index=$i
            break
        fi
    done
    
    # Get next wallpaper
    local next_index=$(( (current_index + 1) % ${#wallpapers[@]} ))
    local next_wallpaper="${wallpapers[$next_index]}"
    
    set_wallpaper "$next_wallpaper" "random" 2
}

# Show current wallpaper info
show_info() {
    if [ ! -f "$CURRENT_WALLPAPER" ]; then
        log_error "No wallpaper currently set"
    fi
    
    local current=$(cat "$CURRENT_WALLPAPER")
    local filename=$(basename "$current")
    local size=$(du -h "$current" | cut -f1)
    local resolution=$(identify -format "%wx%h" "$current" 2>/dev/null || echo "Unknown")
    
    echo "Current Wallpaper Information:"
    echo "  File: $filename"
    echo "  Path: $current"
    echo "  Size: $size"
    echo "  Resolution: $resolution"
}

# Restore last wallpaper (for startup)
restore_wallpaper() {
    if [ -f "$CURRENT_WALLPAPER" ]; then
        local wallpaper=$(cat "$CURRENT_WALLPAPER")
        if [ -f "$wallpaper" ]; then
            log_info "Restoring last wallpaper..."
            set_wallpaper "$wallpaper" "fade" 1
            return 0
        fi
    fi
    
    log_info "No wallpaper to restore, using default"
    return 1
}

# Show usage
show_usage() {
    cat << EOF
Usage: $(basename "$0") [COMMAND] [OPTIONS]

Wallpaper management with SWWW transitions.

COMMANDS:
    set <image> [transition] [duration]
                        Set wallpaper with optional transition effect
    cycle               Cycle to next wallpaper in directory
    random              Set random wallpaper
    clear [color]       Clear to solid color
    info                Show current wallpaper info
    restore             Restore last wallpaper (for startup)
    init                Initialize SWWW daemon
    kill                Kill SWWW daemon

TRANSITIONS:
    wave                Wave effect (default)
    grow                Grow from cursor position
    outer               Grow from center outward
    fade                Simple fade
    wipe                Wipe transition
    slide               Slide transition
    random              Random transition effect

EXAMPLES:
    $(basename "$0") set ~/Pictures/wallpaper.png
    $(basename "$0") set ~/Pictures/wallpaper.png wave 2
    $(basename "$0") cycle
    $(basename "$0") random

STARTUP (add to Hyprland startup.conf):
    exec-once = swww-daemon --format xrgb
    exec-once = ~/.config/hypr/scripts/wallpaper.sh restore

EOF
}

# Main function
main() {
    mkdir -p "$WALLPAPER_DIR"
    mkdir -p "$CACHE_DIR"
    
    local command="${1:-}"
    
    case "$command" in
        set)
            init_swww
            local wallpaper="$2"
            local transition="${3:-wave}"
            local duration="${4:-2}"
            
            if [ -z "$wallpaper" ]; then
                log_error "No wallpaper specified. Use: $(basename "$0") set <image>"
            fi
            
            wallpaper=$(realpath "$wallpaper")
            set_wallpaper "$wallpaper" "$transition" "$duration"
            ;;
            
        cycle)
            init_swww
            cycle_wallpapers
            ;;
            
        random)
            init_swww
            local wallpaper=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | shuf -n 1)
            
            if [ -z "$wallpaper" ]; then
                log_error "No wallpapers found in $WALLPAPER_DIR"
            fi
            
            set_wallpaper "$wallpaper" "random" 2
            ;;
            
        clear)
            init_swww
            clear_wallpaper "$2"
            ;;
            
        info)
            show_info
            ;;
            
        restore)
            init_swww
            restore_wallpaper || log_info "Using default configuration"
            ;;
            
        init)
            init_swww
            ;;
            
        kill)
            if pgrep -x swww-daemon > /dev/null; then
                pkill swww-daemon
                log_success "SWWW daemon stopped"
            else
                log_info "SWWW daemon not running"
            fi
            ;;
            
        -h|--help|help)
            show_usage
            exit 0
            ;;
            
        "")
            log_error "No command specified. Use -h for help."
            ;;
            
        *)
            log_error "Unknown command: $command. Use -h for help."
            ;;
    esac
}

# Run main function
main "$@"