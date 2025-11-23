#!/bin/bash
# LunarHitsNaturally Theme Switcher
# Generates Material Design 3 color schemes from wallpapers

set -e

# Configuration
WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
CACHE_DIR="$HOME/.cache/lunar"
CURRENT_WALLPAPER="$CACHE_DIR/current-wallpaper"
MATUGEN_CONFIG="$HOME/.config/matugen/config.toml"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Functions
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[!]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }

show_banner() {
    echo -e "${PURPLE}"
    cat << "EOF"
    ╦  ╦ ╦╔╗╔╔═╗╦═╗  ╔╦╗╦ ╦╔═╗╔╦╗╔═╗
    ║  ║ ║║║║╠═╣╠╦╝   ║ ╠═╣║╣ ║║║║╣ 
    ╩═╝╚═╝╝╚╝╩ ╩╩╚═   ╩ ╩ ╩╚═╝╩ ╩╚═╝
EOF
    echo -e "${NC}"
}

check_dependencies() {
    local missing=()
    
    for cmd in matugen hyprctl ags; do
        if ! command -v "$cmd" &> /dev/null; then
            missing+=("$cmd")
        fi
    done
    
    if [ ${#missing[@]} -ne 0 ]; then
        log_error "Missing dependencies: ${missing[*]}"
    fi
}

validate_wallpaper() {
    local wallpaper="$1"
    
    # Check if file exists
    if [ ! -f "$wallpaper" ]; then
        log_error "Wallpaper not found: $wallpaper"
    fi
    
    # Check if it's an image
    local mimetype=$(file --mime-type -b "$wallpaper")
    if [[ ! "$mimetype" =~ ^image/ ]]; then
        log_error "File is not an image: $mimetype"
    fi
    
    # Check file size (warn if too small)
    local size=$(stat -c%s "$wallpaper" 2>/dev/null || stat -f%z "$wallpaper" 2>/dev/null)
    if [ "$size" -lt 10000 ]; then
        log_warn "Wallpaper seems very small (${size} bytes)"
    fi
}

generate_colors() {
    local wallpaper="$1"
    
    log_info "Analyzing wallpaper colors..."
    
    # Run matugen with Material Design 3 Expressive scheme
    if matugen image "$wallpaper" \
        --mode dark \
        --type expressive \
        --contrast standard \
        --json dump > "$CACHE_DIR/colors.json" 2>/dev/null; then
        log_success "Color palette generated"
    else
        log_error "Failed to generate color palette"
    fi
}

set_wallpaper() {
    local wallpaper="$1"
    
    log_info "Setting wallpaper..."
    
    # Check which wallpaper daemon is running
    if pgrep -x swww-daemon > /dev/null; then
        # SWWW with smooth transition
        swww img "$wallpaper" \
            --transition-type wave \
            --transition-duration 2 \
            --transition-fps 60 \
            --transition-angle 30
        log_success "Wallpaper set with SWWW"
    elif pgrep -x hyprpaper > /dev/null; then
        # Hyprpaper
        hyprctl hyprpaper preload "$wallpaper"
        hyprctl hyprpaper wallpaper ",$wallpaper"
        log_success "Wallpaper set with Hyprpaper"
    else
        log_warn "No wallpaper daemon detected (hyprpaper/swww)"
        log_info "Starting hyprpaper..."
        hyprpaper &
        sleep 1
        hyprctl hyprpaper preload "$wallpaper"
        hyprctl hyprpaper wallpaper ",$wallpaper"
    fi
    
    # Save current wallpaper path
    echo "$wallpaper" > "$CURRENT_WALLPAPER"
}

reload_configs() {
    log_info "Reloading configurations..."
    
    # Reload Hyprland (this applies new colors from theme.conf)
    hyprctl reload 2>/dev/null && log_success "Hyprland reloaded" || log_warn "Hyprland reload failed"
    
    # Restart AGS for new colors
    if pgrep -x ags > /dev/null; then
        log_info "Restarting AGS..."
        ags quit 2>/dev/null
        sleep 0.5
    fi
    ags run &
    log_success "AGS restarted"
    
    # Reload other apps if needed
    if pgrep -x waybar > /dev/null; then
        pkill -SIGUSR2 waybar && log_success "Waybar reloaded"
    fi
    
    # Reload GTK theme (if using gradience or similar)
    if command -v gsettings &> /dev/null; then
        gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3-dark" 2>/dev/null || true
    fi
}

send_notification() {
    local wallpaper="$1"
    local filename=$(basename "$wallpaper")
    
    # Get primary color for notification
    local primary_color=$(jq -r '.colors.primary.default.hex' "$CACHE_DIR/colors.json" 2>/dev/null || echo "#8aadf4")
    
    # Send notification with preview
    if command -v notify-send &> /dev/null; then
        notify-send \
            --app-name="Lunar Theme" \
            --icon="$wallpaper" \
            --urgency=normal \
            --expire-time=3000 \
            "🌙 Theme Updated" \
            "Applied colors from $filename"
    fi
}

show_color_preview() {
    log_info "Generated Material Design 3 Expressive palette:"
    
    if [ -f "$CACHE_DIR/colors.json" ]; then
        local colors=(
            "primary"
            "secondary"
            "tertiary"
            "surface"
            "error"
        )
        
        for color_name in "${colors[@]}"; do
            local hex=$(jq -r ".colors.${color_name}.default.hex" "$CACHE_DIR/colors.json" 2>/dev/null)
            if [ -n "$hex" ] && [ "$hex" != "null" ]; then
                # Print colored block
                echo -e "  ${color_name^}: \033[48;2;$((16#${hex:1:2}));$((16#${hex:3:2}));$((16#${hex:5:2}))m    \033[0m $hex"
            fi
        done
    fi
}

select_random_wallpaper() {
    if [ ! -d "$WALLPAPER_DIR" ]; then
        log_error "Wallpaper directory not found: $WALLPAPER_DIR"
    fi
    
    # Find random wallpaper
    local wallpaper=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | shuf -n 1)
    
    if [ -z "$wallpaper" ]; then
        log_error "No wallpapers found in $WALLPAPER_DIR"
    fi
    
    echo "$wallpaper"
}

show_usage() {
    cat << EOF
Usage: $(basename "$0") [OPTIONS] [WALLPAPER]

Apply Material Design 3 Expressive theme from wallpaper.

ARGUMENTS:
    WALLPAPER              Path to wallpaper image

OPTIONS:
    -r, --random          Select random wallpaper from $WALLPAPER_DIR
    -p, --preview         Show color preview after generation
    -l, --list            List recent wallpapers
    -c, --current         Reapply current wallpaper theme
    -h, --help            Show this help message

EXAMPLES:
    $(basename "$0") ~/Pictures/wallpaper.png
    $(basename "$0") --random
    $(basename "$0") --current --preview

EOF
}

list_recent_wallpapers() {
    log_info "Recent wallpapers:"
    
    if [ -f "$CURRENT_WALLPAPER" ]; then
        echo -e "  ${GREEN}→${NC} $(cat "$CURRENT_WALLPAPER") ${CYAN}(current)${NC}"
    fi
    
    # Could add history tracking here later
}

# Main function
main() {
    local wallpaper=""
    local show_preview=false
    local use_random=false
    local use_current=false
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -r|--random)
                use_random=true
                shift
                ;;
            -p|--preview)
                show_preview=true
                shift
                ;;
            -l|--list)
                list_recent_wallpapers
                exit 0
                ;;
            -c|--current)
                use_current=true
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            -*)
                log_error "Unknown option: $1"
                ;;
            *)
                wallpaper="$1"
                shift
                ;;
        esac
    done
    
    # Show banner
    show_banner
    
    # Check dependencies
    check_dependencies
    
    # Create cache directory
    mkdir -p "$CACHE_DIR"
    mkdir -p "$WALLPAPER_DIR"
    
    # Determine wallpaper source
    if [ "$use_current" = true ]; then
        if [ -f "$CURRENT_WALLPAPER" ]; then
            wallpaper=$(cat "$CURRENT_WALLPAPER")
            log_info "Using current wallpaper"
        else
            log_error "No current wallpaper found"
        fi
    elif [ "$use_random" = true ]; then
        wallpaper=$(select_random_wallpaper)
        log_info "Selected random wallpaper: $(basename "$wallpaper")"
    elif [ -z "$wallpaper" ]; then
        log_error "No wallpaper specified. Use -h for help."
    fi
    
    # Expand path
    wallpaper=$(realpath "$wallpaper")
    
    # Validate wallpaper
    validate_wallpaper "$wallpaper"
    
    # Generate color scheme
    generate_colors "$wallpaper"
    
    # Show preview if requested
    if [ "$show_preview" = true ]; then
        show_color_preview
    fi
    
    # Set wallpaper
    set_wallpaper "$wallpaper"
    
    # Reload configurations
    reload_configs
    
    # Send notification
    send_notification "$wallpaper"
    
    log_success "🌙 Theme applied successfully!"
    echo ""
}

# Run main function
main "$@"