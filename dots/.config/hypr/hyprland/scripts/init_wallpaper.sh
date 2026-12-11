#!/bin/bash
# AWWW Wallpaper Initialization Script
# Initializes AWWW daemon and sets default wallpaper

set -e

# Configuration
WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
DEFAULT_WALLPAPER="$WALLPAPER_DIR/default.jpg"
CACHE_DIR="$HOME/.cache/lunar"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunar"
CURRENT_WALLPAPER="$CACHE_DIR/current-wallpaper"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[WALLPAPER]${NC} $1"; }
log_success() { echo -e "${GREEN}[WALLPAPER]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WALLPAPER]${NC} $1"; }
log_error() { echo -e "${RED}[WALLPAPER]${NC} $1"; exit 1; }

# Create directories
mkdir -p "$WALLPAPER_DIR"
mkdir -p "$CACHE_DIR"
mkdir -p "$STATE_DIR/generated/hypr/hyprland"
mkdir -p "$STATE_DIR/generated/hypr/hyprlock"
mkdir -p "$STATE_DIR/generated/quickshell"
mkdir -p "$STATE_DIR/generated/kitty"
mkdir -p "$STATE_DIR/generated/kde"
mkdir -p "$HOME/.config/lunar"

# Create symlink to user's Pictures/Wallpapers if it doesn't exist
USER_WALLPAPERS="$HOME/Pictures/Wallpapers"
if [ ! -L "$WALLPAPER_DIR" ] && [ ! -d "$WALLPAPER_DIR" ]; then
    mkdir -p "$USER_WALLPAPERS"
    ln -sf "$USER_WALLPAPERS" "$WALLPAPER_DIR"
    log_info "Created symlink: $WALLPAPER_DIR -> $USER_WALLPAPERS"
elif [ -L "$WALLPAPER_DIR" ]; then
    log_info "Wallpaper symlink already exists"
else
    log_info "Using existing wallpaper directory: $WALLPAPER_DIR"
fi

# Start AWWW daemon
start_awww_daemon() {
    if pgrep -x awww-daemon >/dev/null 2>&1; then
        log_info "AWWW daemon already running"
        return 0
    fi

    log_info "Starting AWWW daemon..."

    # Start new daemon in background
    nohup awww-daemon >/dev/null 2>&1 &
    disown || true
    sleep 1  # Give daemon time to initialize

    if pgrep -x awww-daemon >/dev/null 2>&1; then
        log_success "AWWW daemon started"
    else
        log_error "Failed to start AWWW daemon"
    fi
}

# Find wallpaper to use
find_wallpaper() {
    # Check for current wallpaper from cache
    if [ -f "$CURRENT_WALLPAPER" ]; then
        local cached_wallpaper=$(cat "$CURRENT_WALLPAPER")
        if [ -f "$cached_wallpaper" ]; then
            echo "$cached_wallpaper"
            return 0
        fi
    fi

    # Check for default wallpaper
    if [ -f "$DEFAULT_WALLPAPER" ]; then
        echo "$DEFAULT_WALLPAPER"
        return 0
    fi

    # Find any wallpaper in directory
    local wallpaper=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | head -n1)
    if [ -n "$wallpaper" ]; then
        echo "$wallpaper"
        return 0
    fi

    # No wallpaper found
    return 1
}

# Set wallpaper with AWWW
set_wallpaper() {
    local wallpaper="$1"

    log_info "Setting wallpaper: $(basename "$wallpaper")"

    # Set wallpaper with smooth transition
    if awww img "$wallpaper" \
        --transition-type wave \
        --transition-duration 2 \
        --transition-fps 60 \
        --transition-angle 30; then

        log_success "Wallpaper set successfully"

        # Cache current wallpaper
        echo "$wallpaper" > "$CURRENT_WALLPAPER"

        # Trigger theme update if matugen is available
        if command -v matugen &> /dev/null; then
            log_info "Updating theme colors..."
            matugen image "$wallpaper" --mode dark --type scheme-expressive --source-color-index 0 >/dev/null 2>&1 && \
            log_success "Theme colors updated"
        fi

    else
        log_error "Failed to set wallpaper"
    fi
}

# Create default wallpaper placeholder
create_default_wallpaper() {
    log_warn "No wallpapers found, creating placeholder..."

    # Create a simple colored background as placeholder
    # This is a fallback - users should add their own wallpapers
    convert -size 1920x1080 xc:'#1e1e2e' "$DEFAULT_WALLPAPER" 2>/dev/null || {
        log_warn "ImageMagick not available, skipping placeholder creation"
        return 1
    }

    log_info "Created placeholder wallpaper: $DEFAULT_WALLPAPER"
    echo "$DEFAULT_WALLPAPER"
}

# Main function
main() {
    log_info "Initializing wallpaper system..."

    # Start AWWW daemon
    start_awww_daemon

    # Find wallpaper
    local wallpaper=$(find_wallpaper)

    if [ -z "$wallpaper" ]; then
        # No wallpaper found, create placeholder
        wallpaper=$(create_default_wallpaper)

        if [ -z "$wallpaper" ]; then
            log_error "Could not find or create wallpaper"
        fi
    fi

    # Set the wallpaper
    set_wallpaper "$wallpaper"

    log_success "Wallpaper initialization complete"
}

# Run main function
main "$@"
