#!/bin/bash
# Theme management module

# Theme directory
THEME_DIR="$PROJECT_ROOT/themes"

# Install themes
install_themes() {
    log_info "Installing themes..."
    
    # Create themes directory
    mkdir -p "$HOME/.config/themes"
    
    # Copy theme files
    if [[ -d "$THEME_DIR" ]]; then
        cp -r "$THEME_DIR"/* "$HOME/.config/themes/" 2>/dev/null || log_warn "Some theme files failed to copy"
        log_success "Theme files copied"
    else
        log_warn "Themes directory not found, creating default theme"
        create_default_theme
    fi
    
    # Set default theme
    set_theme "${THEME:-default}"
    
    # Generate theme if wallpaper exists
    if [[ -f "$HOME/.config/hypr/wallpaper.png" ]]; then
        generate_theme_from_wallpaper
    fi
}

# Create default theme
create_default_theme() {
    log_info "Creating default theme..."
    
    mkdir -p "$HOME/.config/themes"
    
    # Create basic theme configuration
    cat > "$HOME/.config/themes/default.conf" << EOF
# Default LunarHitsNaturally Theme
# Generated on $(date)

# Colors
\$primary = rgba(0DB7D4FF)
\$secondary = rgba(31313600)
\$accent = rgba(FF6B35FF)
\$background = rgba(0A0A0AFF)
\$surface = rgba(1E1E1EFF)
\$text = rgba(FFFFFFFF)
\$text_dim = rgba(AAAAAAFF)

# Animation timings
\$fast_animation = 150ms
\$normal_animation = 250ms
\$slow_animation = 400ms

# Gaps and sizing
\$border_size = 2
\$gaps_in = 4
\$gaps_out = 5
\$rounding = 18
EOF
    
    success "Default theme created"
}

# Set active theme
set_theme() {
    local theme_name="$1"
    local theme_file="$HOME/.config/themes/$theme_name.conf"
    
    if [[ ! -f "$theme_file" ]]; then
        log_warn "Theme file not found: $theme_file, using default"
        theme_name="default"
        theme_file="$HOME/.config/themes/default.conf"
    fi
    
    log_info "Setting theme: $theme_name"
    
    # Apply theme to configuration files
    apply_theme_to_configs "$theme_name"
    
    # Update theme reference
    echo "$theme_name" > "$HOME/.config/.current_theme"
    
    success "Theme '$theme_name' applied"
}

# Apply theme to configuration files
apply_theme_to_configs() {
    local theme_name="$1"
    local theme_file="$HOME/.config/themes/$theme_name.conf"
    
    # Source theme variables
    source "$theme_file"
    
    # Update Hyprland configuration
    update_hyprland_theme
    
    # Update Rofi configuration
    update_rofi_theme
    
    # Update AGS theme if exists
    if [[ -d "$HOME/.config/ags" ]]; then
        update_ags_theme
    fi
}

# Update Hyprland theme
update_hyprland_theme() {
    local conf_file="$HOME/.config/hypr/hyprland/colors.conf"
    
    # Create/update colors.conf
    cat > "$conf_file" << EOF
# Theme colors for $THEME_NAME
# Auto-generated from theme system

# Primary colors
\$primary = $primary
\$secondary = $secondary

# Accent colors  
\$accent = $accent

# Background colors
\$background = $background
\$surface = $surface

# Text colors
\$text = $text
\$text_dim = $text_dim

# Border colors
col.active_border = \$primary
col.inactive_border = \$secondary
EOF
    
    log_debug "Updated Hyprland colors: $conf_file"
}

# Update Rofi theme
update_rofi_theme() {
    local rofi_colors_file="$HOME/.config/rofi/colors/colors.rasi"
    local rofi_theme_file="$HOME/.config/rofi/config.rasi"
    
    # Update Rofi colors
    if [[ -d "$(dirname "$rofi_colors_file")" ]]; then
        cat > "$rofi_colors_file" << EOF
* {
    background: $background;
    surface: $surface;
    text: $text;
    text-dim: $text_dim;
    primary: $primary;
    accent: $accent;
}
EOF
    fi
    
    log_debug "Updated Rofi theme"
}

# Update AGS theme
update_ags_theme() {
    local ags_theme_file="$HOME/.config/ags/themes/theme.js"
    
    if [[ -d "$(dirname "$ags_theme_file")" ]]; then
        cat > "$ags_theme_file" << EOF
// AGS Theme for $THEME_NAME
// Auto-generated from theme system

export const theme = {
    primary: '$primary',
    secondary: '$secondary',
    accent: '$accent',
    background: '$background',
    surface: '$surface',
    text: '$text',
    textDim: '$text_dim',
};
EOF
    fi
    
    log_debug "Updated AGS theme"
}

# Generate theme from wallpaper
generate_theme_from_wallpaper() {
    local wallpaper_path="$HOME/.config/hypr/wallpaper.png"
    
    if ! command_exists matugen; then
        log_warn "matugen not found, skipping wallpaper theme generation"
        return 0
    fi
    
    log_info "Generating theme from wallpaper..."
    
    # Generate colors from wallpaper
    if matugen image "$wallpaper_path" >/dev/null 2>&1; then
        log_success "Theme generated from wallpaper"
    else
        log_warn "Failed to generate theme from wallpaper"
    fi
}

# List available themes
list_themes() {
    log_info "Available themes:"
    
    if [[ ! -d "$HOME/.config/themes" ]]; then
        log_info "No themes directory found"
        return 0
    fi
    
    local current_theme=$(cat "$HOME/.config/.current_theme" 2>/dev/null || echo "default")
    
    for theme_file in "$HOME/.config/themes"/*.conf; do
        if [[ -f "$theme_file" ]]; then
            local theme_name=$(basename "$theme_file" .conf)
            local status=""
            
            if [[ "$theme_name" == "$current_theme" ]]; then
                status=" (current)"
            fi
            
            echo "  - $theme_name$status"
        fi
    done
    
    log_info "Current theme: $current_theme"
}

# Preview theme
preview_theme() {
    local theme_name="$1"
    local theme_file="$HOME/.config/themes/$theme_name.conf"
    
    if [[ ! -f "$theme_file" ]]; then
        log_error "Theme not found: $theme_name"
        return 1
    fi
    
    log_info "Previewing theme: $theme_name"
    echo ""
    
    # Show theme variables
    echo "Theme Configuration:"
    echo "==================="
    
    while IFS= read -r line; do
        if [[ "$line" =~ ^\$[a-zA-Z_]+ ]]; then
            echo "  $line"
        fi
    done < "$theme_file"
    
    echo ""
    read -p "Apply this theme? (y/N): " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        set_theme "$theme_name"
    fi
}

# Export theme
export_theme() {
    local theme_name="$1"
    local export_path="$2"
    
    if [[ -z "$theme_name" || -z "$export_path" ]]; then
        log_error "Theme name and export path required"
        return 1
    fi
    
    local theme_file="$HOME/.config/themes/$theme_name.conf"
    
    if [[ ! -f "$theme_file" ]]; then
        log_error "Theme not found: $theme_name"
        return 1
    fi
    
    log_info "Exporting theme '$theme_name' to $export_path"
    
    # Create export directory
    mkdir -p "$(dirname "$export_path")"
    
    # Copy theme file and add metadata
    {
        echo "# LunarHitsNaturally Theme Export"
        echo "# Theme: $theme_name"
        echo "# Exported: $(date)"
        echo ""
        cat "$theme_file"
    } > "$export_path"
    
    success "Theme exported to $export_path"
}