#!/bin/bash
# AWWW Wallpaper Manager with Material Design 3 Theme Generation
# Integrated with Matugen for dynamic color palette generation

set -e

WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
CACHE_DIR="$HOME/.cache/lunar"
SPAN_CACHE_DIR="$CACHE_DIR/span-cache"
CONFIG_DIR="$HOME/.config"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunar"
CURRENT_WALLPAPER="$CACHE_DIR/current-wallpaper"
MATUGEN_CONFIG="$CONFIG_DIR/matugen/config.toml"
MATUGEN_SOURCE_COLOR_INDEX="${MATUGEN_SOURCE_COLOR_INDEX:-0}"
AUTO_SPAN_WALLPAPERS="${AUTO_SPAN_WALLPAPERS:-1}"
WALLPAPER_SPAN_HELPER="$CONFIG_DIR/hypr/hyprland/scripts/wallpaper-span.sh"

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; exit 1; }
log_warn() { echo -e "${YELLOW}[⚠]${NC} $1"; }

ensure_cache_dirs() {
    mkdir -p "$CACHE_DIR" "$SPAN_CACHE_DIR"
}

kconfig_writer() {
    if command -v kwriteconfig6 &> /dev/null; then
        echo "kwriteconfig6"
        return 0
    fi

    if command -v kwriteconfig5 &> /dev/null; then
        echo "kwriteconfig5"
        return 0
    fi

    return 1
}

apply_kde_colors() {
    local scheme_file="$HOME/.local/share/color-schemes/Matugen.colors"
    local generated_kdeglobals="$STATE_DIR/generated/kde/kdeglobals"
    local live_kdeglobals="$HOME/.config/kdeglobals"
    local writer=""

    if [[ ! -f "$scheme_file" ]]; then
        log_warn "KDE color scheme file not found, skipping Dolphin/KDE color apply"
        return 0
    fi

    writer="$(kconfig_writer || true)"

    if [[ -n "$writer" && -f "$generated_kdeglobals" ]]; then
        local current_group=""
        local line=""
        local key=""
        local value=""

        while IFS= read -r line || [[ -n "$line" ]]; do
            [[ -z "$line" ]] && continue
            [[ "$line" =~ ^[[:space:]]*[#\;] ]] && continue

            if [[ "$line" =~ ^\[(.+)\]$ ]]; then
                current_group="${BASH_REMATCH[1]}"
                continue
            fi

            if [[ -n "$current_group" && "$line" == *=* ]]; then
                key="${line%%=*}"
                value="${line#*=}"
                "$writer" --file "$live_kdeglobals" --group "$current_group" --key "$key" "$value" >/dev/null 2>&1 || true
            fi
        done < "$generated_kdeglobals"

        "$writer" --file "$live_kdeglobals" --group "General" --key "ColorScheme" "Matugen" >/dev/null 2>&1 || true
        "$writer" --file "$live_kdeglobals" --group "General" --key "Name" "Matugen" >/dev/null 2>&1 || true
        "$writer" --file "$live_kdeglobals" --group "Icons" --key "Theme" "breeze" >/dev/null 2>&1 || true
        "$writer" --file "$live_kdeglobals" --group "KDE" --key "widgetStyle" "Breeze" >/dev/null 2>&1 || true
        "$writer" --file "$live_kdeglobals" --group "General" --key "TerminalApplication" "kitty -1" >/dev/null 2>&1 || true
    fi

    if command -v plasma-apply-colorscheme &> /dev/null; then
        if plasma-apply-colorscheme Matugen >/dev/null 2>&1; then
            log_success "✅ KDE applications switched to Matugen colors"
            return 0
        fi
    fi

    log_success "✅ KDE applications updated through kdeglobals"
}

# ============================================================================
# MATUGEN INTEGRATION FUNCTIONS
# ============================================================================

# Check if matugen is installed
check_matugen() {
    if ! command -v matugen &> /dev/null; then
        log_warn "Matugen not installed. Theme generation disabled."
        log_warn "Install with: paru -S matugen or yay -S matugen"
        return 1
    fi
    return 0
}

# Generate material design colors from wallpaper
generate_theme() {
    local wallpaper="$1"
    local scheme="${2:-scheme-tonal-spot}"
    local mode="${3:-dark}"
    
    if ! check_matugen; then
        return 1
    fi
    
    log_info "🎨 Generating Material Design 3 colors..."
    
    # Create state and cache directories
    mkdir -p "$STATE_DIR" "$CACHE_DIR"
    mkdir -p "$CACHE_DIR/schemes"
    
    # Create required directories for config outputs
    mkdir -p "$CONFIG_DIR/hypr/hyprland"
    mkdir -p "$CONFIG_DIR/hypr/hyprlock"
    mkdir -p "$CONFIG_DIR/gtk-3.0"
    mkdir -p "$CONFIG_DIR/gtk-4.0"
    mkdir -p "$CONFIG_DIR/alacritty"
    mkdir -p "$CONFIG_DIR/qt5ct/colors"
    mkdir -p "$CONFIG_DIR/qt6ct/colors"
    mkdir -p "$CONFIG_DIR/rofi"
    mkdir -p "$CONFIG_DIR/fuzzel"
    mkdir -p "$CONFIG_DIR/lunar"
    mkdir -p "$STATE_DIR/generated/hypr/hyprland"
    mkdir -p "$STATE_DIR/generated/hypr/hyprlock"
    mkdir -p "$STATE_DIR/generated/quickshell"
    mkdir -p "$STATE_DIR/generated/kitty"
    mkdir -p "$STATE_DIR/generated/kde"
    mkdir -p "$HOME/.local/share/color-schemes"
    mkdir -p "$CONFIG_DIR/lunar-colors"
    
    # Run matugen with specified scheme - this processes ALL templates
    if matugen image "$wallpaper" \
        --mode "$mode" \
        --type "$scheme" \
        --source-color-index "$MATUGEN_SOURCE_COLOR_INDEX" \
        --json hex \
        -c "$MATUGEN_CONFIG"; then
        
        log_success "✅ Material Design 3 colors generated (scheme: $scheme, mode: $mode)"
        
        # Store metadata about the scheme
        cat > "$STATE_DIR/active-scheme.json" << EOF
{
  "wallpaper": "$wallpaper",
  "scheme": "$scheme",
  "mode": "$mode",
  "generated_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
        
        # Apply all system-wide color updates
        apply_color_system "$wallpaper" "$scheme" "$mode"
        
        return 0
    else
        log_warn "Matugen generation failed"
        return 1
    fi
}

# Apply colors to all system components
apply_color_system() {
    local wallpaper="$1"
    local scheme="$2"
    local mode="$3"
    
    log_info "🎨 Applying colors to all system components..."
    
    # Reload Hyprland config (includes sourced colors.conf)
    if command -v hyprctl &> /dev/null; then
        hyprctl reload && log_success "✅ Hyprland reloaded"
    fi
    
    # Apply GTK/Qt theme (automatic via CSS variables)
    log_success "✅ GTK 3/4 colors applied"
    log_success "✅ Qt 5/6 colors applied"
    apply_kde_colors
    
    # Reload terminal emulators if running
    if pgrep -x kitty > /dev/null; then
        # Kitty will need to be restarted or send signal
        log_info "💡 Restart Kitty to apply new colors: pkill -HUP kitty"
    fi
    
    log_success "✅ Quickshell theme watcher will pick up colors if the shell is running"

    log_success "🎨 Color system fully applied!"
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

maybe_apply_spanned_wallpaper() {
    local wallpaper="$1"
    local transition="$2"
    local duration="$3"
    [[ "$AUTO_SPAN_WALLPAPERS" == "1" ]] || return 1
    [[ -x "$WALLPAPER_SPAN_HELPER" ]] || return 1

    local helper_output helper_status
    helper_output="$("$WALLPAPER_SPAN_HELPER" apply "$wallpaper" "$transition" "$duration" 2>&1)" || helper_status=$?
    helper_status="${helper_status:-0}"

    case "$helper_status" in
        0)
            if [[ -n "$helper_output" ]]; then
                while IFS= read -r line; do
                    [[ -n "$line" ]] && log_info "$line"
                done <<< "$helper_output"
            fi
            return 0
            ;;
        1)
            return 1
            ;;
        *)
            if [[ -n "$helper_output" ]]; then
                while IFS= read -r line; do
                    [[ -n "$line" ]] && log_warn "Auto-span: $line"
                done <<< "$helper_output"
            else
                log_warn "Auto-span helper failed"
            fi
            return 1
            ;;
    esac
}

# Read a field from active-scheme.json without spawning python
read_active_field() {
    local field="$1"
    local fallback="$2"

    if [[ -f "$STATE_DIR/active-scheme.json" ]] && command -v jq &>/dev/null; then
        local val
        val=$(jq -r ".${field} // empty" "$STATE_DIR/active-scheme.json" 2>/dev/null)
        echo "${val:-$fallback}"
    else
        echo "$fallback"
    fi
}

# Generate a full Material You theme from a specific hex color
generate_theme_from_color() {
    local hex_color="$1"
    local scheme="${2:-}"
    local mode="${3:-}"

    if ! check_matugen; then
        return 1
    fi

    scheme="${scheme:-$(read_active_field scheme scheme-tonal-spot)}"
    mode="${mode:-$(read_active_field mode dark)}"

    # Normalize: strip leading # if present, then re-add
    hex_color="${hex_color#\#}"
    hex_color="#${hex_color}"

    log_info "🎨 Generating Material Design 3 colors from custom color ${hex_color}..."

    mkdir -p "$STATE_DIR" "$CACHE_DIR"

    if matugen color hex "$hex_color" \
        --mode "$mode" \
        --type "$scheme" \
        --json hex \
        -c "$MATUGEN_CONFIG"; then

        log_success "✅ Material Design 3 colors generated from custom color (scheme: $scheme, mode: $mode)"

        local wallpaper=""
        if [[ -f "$CURRENT_WALLPAPER" ]]; then
            wallpaper=$(cat "$CURRENT_WALLPAPER")
        fi

        cat > "$STATE_DIR/active-scheme.json" << EOF
{
  "wallpaper": "$wallpaper",
  "scheme": "$scheme",
  "mode": "$mode",
  "source": "custom",
  "custom_color": "$hex_color",
  "generated_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF

        apply_color_system "$wallpaper" "$scheme" "$mode"
        return 0
    else
        log_warn "Matugen color generation failed for $hex_color"
        return 1
    fi
}

# Pick a color interactively from the screen using hyprpicker
pick_color() {
    if ! command -v hyprpicker &>/dev/null; then
        log_warn "hyprpicker is not installed."
        if command -v notify-send &>/dev/null; then
            notify-send -u normal "Lunar Theme" "hyprpicker is required for the eyedropper.\nInstall with: yay -S hyprpicker"
        fi
        return 1
    fi

    local picked_hex
    picked_hex=$(hyprpicker -a -f hex 2>/dev/null || true)

    if [[ -z "$picked_hex" ]]; then
        log_info "Color picking cancelled."
        return 0
    fi

    generate_theme_from_color "$picked_hex"
}

# Reset theme back to wallpaper-derived palette
reset_theme() {
    local wallpaper=""
    local scheme
    local mode

    if [[ -f "$CURRENT_WALLPAPER" ]]; then
        wallpaper=$(cat "$CURRENT_WALLPAPER")
    fi

    if [[ -z "$wallpaper" ]]; then
        log_error "No current wallpaper found to reset theme."
        return 1
    fi

    scheme="$(read_active_field scheme scheme-tonal-spot)"
    mode="$(read_active_field mode dark)"

    log_info "Resetting theme to wallpaper colors..."
    generate_theme "$wallpaper" "$scheme" "$mode"
}

# Switch between color schemes
switch_scheme() {
    local new_scheme="$1"
    local wallpaper="$2"
    local mode="${3:-}"
    local source
    local custom_color

    source="$(read_active_field source "")"
    custom_color="$(read_active_field custom_color "")"

    if [[ "$source" == "custom" && -n "$custom_color" ]]; then
        mode="${mode:-$(read_active_field mode dark)}"
        log_info "Switching custom color scheme to $new_scheme..."
        generate_theme_from_color "$custom_color" "$new_scheme" "$mode"
        return 0
    fi
    
    if [ -z "$wallpaper" ]; then
        if [ -f "$CURRENT_WALLPAPER" ]; then
            wallpaper=$(cat "$CURRENT_WALLPAPER")
        else
            log_error "No wallpaper specified and no current wallpaper found"
        fi
    fi

    if [ -z "$mode" ]; then
        mode="$(read_active_field mode dark)"
    fi

    mode="${mode:-dark}"
    
    log_info "Switching to $new_scheme scheme..."
    generate_theme "$wallpaper" "$new_scheme" "$mode"
}

# Switch between light/dark modes
switch_mode() {
    local new_mode="$1"
    local scheme="${2:-}"
    local wallpaper="$3"
    local source
    local custom_color

    source="$(read_active_field source "")"
    custom_color="$(read_active_field custom_color "")"

    if [[ "$source" == "custom" && -n "$custom_color" ]]; then
        scheme="${scheme:-$(read_active_field scheme scheme-tonal-spot)}"
        log_info "Switching custom color theme to $new_mode mode..."
        generate_theme_from_color "$custom_color" "$scheme" "$new_mode"
        return 0
    fi

    scheme="${scheme:-scheme-tonal-spot}"
    
    if [ -z "$wallpaper" ]; then
        if [ -f "$CURRENT_WALLPAPER" ]; then
            wallpaper=$(cat "$CURRENT_WALLPAPER")
        else
            log_error "No wallpaper specified and no current wallpaper found"
        fi
    fi
    
    log_info "Switching to $new_mode mode..."
    generate_theme "$wallpaper" "$scheme" "$new_mode"
}

# Get current active scheme
get_active_scheme() {
    if [ -f "$STATE_DIR/active-scheme.json" ]; then
        cat "$STATE_DIR/active-scheme.json"
    else
        echo '{
  "wallpaper": "unknown",
  "scheme": "scheme-tonal-spot",
  "mode": "dark",
  "generated_at": null
}'
    fi
}

# List available schemes
list_schemes() {
    cat << EOF
Available color schemes:
  scheme-tonal-spot   - Material 3 default (balanced, natural)
  scheme-vibrant      - High saturation (vivid)
  scheme-expressive   - Bold, artistic colors
  scheme-rainbow      - Hue-shifted playful palette
  scheme-fruit-salad  - Fresh and colorful accent split
  scheme-monochrome   - Desaturated, minimal palette
  scheme-neutral      - Neutral, balanced palette
  scheme-content      - Content-first harmonized colors
  scheme-fidelity     - Closest to source image color

Use: $(basename "$0") scheme <scheme-name>
Example: $(basename "$0") scheme scheme-vibrant
EOF
}

# List available modes
list_modes() {
    cat << EOF
Available modes:
  light  - Bright theme for daytime
  dark   - Dark theme for nighttime
  auto   - Auto-switch based on system time (TODO)

Use: $(basename "$0") mode <mode>
Example: $(basename "$0") mode light
EOF
}

# Initialize AWWW daemon if not running
init_awww() {
    if ! pgrep -x awww-daemon > /dev/null; then
        log_info "Starting AWWW daemon..."
        awww-daemon &
        sleep 1
    fi
    
    # Query to ensure daemon is ready
    if awww query &>/dev/null; then
        log_success "AWWW daemon ready"
        return 0
    else
        log_error "Failed to start AWWW daemon"
    fi
}

# Set wallpaper with transition effect
set_wallpaper() {
    local wallpaper="$1"
    local transition="${2:-wave}"
    local duration="${3:-2}"
    local scheme="${4:-scheme-tonal-spot}"
    local mode="${5:-dark}"
    
    if [ ! -f "$wallpaper" ]; then
        log_error "Wallpaper not found: $wallpaper"
    fi

    ensure_cache_dirs
    
    log_info "Setting wallpaper with $transition transition..."

    if maybe_apply_spanned_wallpaper "$wallpaper" "$transition" "$duration"; then
        echo "$wallpaper" > "$CURRENT_WALLPAPER"
        log_success "Wallpaper spanned across monitors: $(basename "$wallpaper")"
        generate_theme "$wallpaper" "$scheme" "$mode"
        return 0
    fi
    
    case "$transition" in
        wave)
            apply_with_transition "$wallpaper" "" "wave" "$duration"
            ;;
        grow)
            apply_with_transition "$wallpaper" "" "grow" "$duration"
            ;;
        outer)
            apply_with_transition "$wallpaper" "" "outer" "$duration"
            ;;
        fade)
            apply_with_transition "$wallpaper" "" "fade" "$duration"
            ;;
        wipe)
            apply_with_transition "$wallpaper" "" "wipe" "$duration"
            ;;
        random)
            local transitions=(wave grow outer fade wipe slide)
            local random_transition=${transitions[$RANDOM % ${#transitions[@]}]}
            set_wallpaper "$wallpaper" "$random_transition" "$duration" "$scheme" "$mode"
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
    
    # Generate theme colors
    generate_theme "$wallpaper" "$scheme" "$mode"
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
    awww clear "$color"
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

Wallpaper management with AWWW transitions and Material Design 3 theme generation.

COMMANDS:
    set <image> [transition] [duration] [scheme] [mode]
                        Set wallpaper with optional transition, scheme, and mode
    cycle               Cycle to next wallpaper in directory
    random              Set random wallpaper
    clear [color]       Clear to solid color
    scheme <scheme>     Switch color scheme
    mode <mode>         Switch between light/dark modes
    custom-color <hex>  Generate theme from a specific hex color
    pick-color          Pick a color from screen with hyprpicker to generate theme
    reset-theme         Reset theme back to wallpaper-derived palette
    info                Show current wallpaper info
    active-scheme       Show currently active color scheme
    list-schemes        List available color schemes
    list-modes          List available modes
    restore             Restore last wallpaper (for startup)
    init                Initialize AWWW daemon
    kill                Kill AWWW daemon

TRANSITIONS:
    wave                Wave effect (default)
    grow                Grow from cursor position
    outer               Grow from center outward
    fade                Simple fade
    wipe                Wipe transition
    slide               Slide transition
    random              Random transition effect

COLOR SCHEMES:
    scheme-tonal-spot   Material 3 default (balanced)
    scheme-vibrant      High saturation (vivid)
    scheme-expressive   Bold, artistic colors
    scheme-rainbow      Hue-shifted playful palette
    scheme-fruit-salad  Fresh colorful split palette
    scheme-monochrome   Desaturated (minimalist)
    scheme-neutral      Neutral, balanced
    scheme-content      Content-first harmonized palette
    scheme-fidelity     Closest to source image

MODES:
    light               Bright theme for daytime
    dark                Dark theme for nighttime
    auto                Auto-switch based on time (TODO)

EXAMPLES:
    $(basename "$0") set ~/Pictures/wallpaper.png
    $(basename "$0") set ~/Pictures/wallpaper.png wave 2 scheme-vibrant dark
    $(basename "$0") cycle
    $(basename "$0") random
    $(basename "$0") scheme scheme-monochrome
    $(basename "$0") mode light
    $(basename "$0") active-scheme

STARTUP (add to Hyprland startup.conf):
    exec-once = awww-daemon
    exec-once = ~/.config/hypr/hyprland/scripts/wallpaper.sh restore

THEME GENERATION:
    - Requires: matugen (install with: paru -S matugen)
    - Colors are generated automatically when setting wallpaper
    - Schemes affect color saturation and tone
    - Modes affect light/dark variants
    - Generated colors are cached in ~/.cache/lunar/

EOF
}

# Main function
main() {
    mkdir -p "$WALLPAPER_DIR"
    mkdir -p "$CACHE_DIR"
    mkdir -p "$STATE_DIR"
    
    local command="${1:-}"
    
    case "$command" in
        set)
            init_awww
            local wallpaper="$2"
            local transition="${3:-wave}"
            local duration="${4:-2}"
            local scheme="${5:-scheme-tonal-spot}"
            local mode="${6:-dark}"
            
            if [ -z "$wallpaper" ]; then
                log_error "No wallpaper specified. Use: $(basename "$0") set <image>"
            fi
            
            wallpaper=$(realpath "$wallpaper")
            set_wallpaper "$wallpaper" "$transition" "$duration" "$scheme" "$mode"
            ;;
            
        cycle)
            init_awww
            cycle_wallpapers
            ;;
            
        random)
            init_awww
            local wallpaper=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | shuf -n 1)
            
            if [ -z "$wallpaper" ]; then
                log_error "No wallpapers found in $WALLPAPER_DIR"
            fi
            
            set_wallpaper "$wallpaper" "random" 2
            ;;
            
        clear)
            init_awww
            clear_wallpaper "$2"
            ;;
            
        scheme)
            local new_scheme="$2"
            if [ -z "$new_scheme" ]; then
                list_schemes
                exit 0
            fi
            switch_scheme "$new_scheme"
            ;;
            
        mode)
            local new_mode="$2"
            if [ -z "$new_mode" ]; then
                list_modes
                exit 0
            fi
            switch_mode "$new_mode"
            ;;

        custom-color)
            local hex_color="$2"
            if [ -z "$hex_color" ]; then
                log_error "No color specified. Use: $(basename "$0") custom-color '#RRGGBB'"
            fi
            generate_theme_from_color "$hex_color" "${3:-}" "${4:-}"
            ;;

        pick-color|picker)
            pick_color
            ;;

        reset-theme|reset)
            reset_theme
            ;;
            
        info)
            show_info
            ;;
            
        active-scheme|current-scheme|active)
            get_active_scheme
            ;;
            
        list-schemes)
            list_schemes
            ;;
            
        list-modes)
            list_modes
            ;;
            
        restore)
            init_awww
            restore_wallpaper || log_info "Using default configuration"
            ;;
            
        init)
            init_awww
            ;;
            
        kill)
            if pgrep -x awww-daemon > /dev/null; then
                pkill awww-daemon
                log_success "AWWW daemon stopped"
            else
                log_info "AWWW daemon not running"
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
