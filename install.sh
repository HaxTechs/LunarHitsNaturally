#!/bin/bash
# LunarHitsNaturally Installation Script - Main Entry Point

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$SCRIPT_DIR"
LOG_FILE="/tmp/lunarhitsnaturally-install.log"

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log() { 
    echo -e "${BLUE}[INFO]${NC} $1" | tee -a "$LOG_FILE"
}

success() { 
    echo -e "${GREEN}[✓]${NC} $1" | tee -a "$LOG_FILE"
}

warn() { 
    echo -e "${YELLOW}[!]${NC} $1" | tee -a "$LOG_FILE"
}

error() { 
    echo -e "${RED}[✗]${NC} $1" | tee -a "$LOG_FILE"
    exit 1
}

# Include utility modules
source "$SCRIPT_DIR/scripts/modules/colors.sh"
source "$SCRIPT_DIR/scripts/modules/logging.sh"
source "$SCRIPT_DIR/scripts/modules/system.sh"

# Include functional modules
source "$SCRIPT_DIR/scripts/modules/dependencies.sh"
source "$SCRIPT_DIR/scripts/modules/backup.sh"
source "$SCRIPT_DIR/scripts/modules/graphics.sh"
source "$SCRIPT_DIR/scripts/modules/validation.sh"

main() {
    clear 2>/dev/null || true
    print_banner
    
    # Parse command line arguments
    parse_arguments "$@"
    
    # Initialize installation
    init_installation
    
    # Initialize logging
    init_log
    log_system_info
    
    # Check system compatibility
    validate_system_compatibility
    
    # Install dependencies
    install_dependencies
    
    # Backup existing configs
    backup_existing_configs
    
    # Install configuration files
    install_configurations

    # Prepare runtime, wallpaper/colors, and monitor defaults before validation
    post_installation

    # Validate installation
    validate_installation
    
    # Generate final report
    log_installation_summary
    
    # Print next steps
    print_next_steps
}

# Initialize installation directory structure
init_installation() {
    log "Initializing LunarHitsNaturally installation..."
    
    # Create installation directories
    mkdir -p "$HOME/.config/lunarhitsnaturally-backup"
    mkdir -p "$HOME/.local/share/lunarhitsnaturally"
    
    success "Installation initialized"
}

# Parse command line arguments
parse_arguments() {
    SKIP_DEPS=false
    FORCE_INSTALL=false

    while [[ $# -gt 0 ]]; do
        case $1 in
            --skip-deps)
                SKIP_DEPS=true
                shift
                ;;
            --force)
                FORCE_INSTALL=true
                shift
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                warn "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

# Display help information
show_help() {
    cat << EOF
LunarHitsNaturally Installation Script

Usage: $0 [OPTIONS]

Options:
    --skip-deps      Skip dependency installation
    --force          Force installation even if issues detected
    --help           Show this help message

Examples:
    $0                # Standard installation
    $0 --skip-deps    # Skip dependency installation
    $0 --force        # Force installation

EOF
}

# Install configuration files
install_configurations() {
    log_info "Installing configuration files..."
    
    local config_source="$PROJECT_ROOT/dots/.config"
    local target_dir="$HOME/.config"
    
    # Ensure target directory exists
    mkdir -p "$target_dir"
    
    # Copy configuration files
    if [[ -d "$config_source" ]]; then
        log_info "Copying configuration files from $config_source to $target_dir"
        
        # Use rsync for better handling if available, otherwise use cp
        if command_exists rsync; then
            if ! rsync -av --exclude='.*' --exclude='node_modules' "$config_source/" "$target_dir/"; then
                log_error "Failed to copy configuration files with rsync"
                return 1
            fi
        else
            local item=""
            for item in "$config_source"/*; do
                [[ "$(basename "$item")" == "node_modules" ]] && continue
                if ! cp -r "$item" "$target_dir/"; then
                    log_error "Failed to copy configuration file: $item"
                    return 1
                fi
            done
        fi
        
        success "Configuration files installed"
    else
        log_error "Configuration source directory not found: $config_source"
        return 1
    fi
    
    # Set correct permissions for scripts
    find "$HOME/.config/hypr" \( -name "*.sh" -o -name "*.py" \) -exec chmod +x {} \; 2>/dev/null || true
    find "$HOME/.config/rofi" -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true
    
    log_info "Configuration installation completed"
}

run_privileged() {
    if [[ $EUID -eq 0 ]]; then
        "$@"
    elif sudo -n true >/dev/null 2>&1; then
        sudo "$@"
    elif [[ -t 0 && "$FORCE_INSTALL" != "true" ]]; then
        sudo "$@"
    else
        return 1
    fi
}

configure_desktop_defaults() {
    log_info "Applying desktop defaults..."

    if command_exists gsettings; then
        gsettings set org.gnome.desktop.interface color-scheme "prefer-dark" >/dev/null 2>&1 || true
        gsettings set org.gnome.desktop.interface gtk-theme "Adwaita" >/dev/null 2>&1 || true
        gsettings set org.gnome.desktop.interface icon-theme "lunar-icons" >/dev/null 2>&1 || true
    fi

    if command_exists xdg-mime; then
        xdg-mime default org.kde.dolphin.desktop inode/directory application/x-gnome-saved-search >/dev/null 2>&1 || true
        xdg-mime default org.kde.gwenview.desktop image/jpeg image/png image/webp image/gif image/bmp image/tiff image/avif image/heic >/dev/null 2>&1 || true
        xdg-mime default org.kde.ark.desktop application/zip application/x-7z-compressed application/x-rar application/vnd.rar application/x-tar application/x-compressed-tar application/x-bzip-compressed-tar application/x-xz-compressed-tar >/dev/null 2>&1 || true
    fi

    if command_exists systemctl; then
        if ! systemctl is-enabled sddm.service >/dev/null 2>&1; then
            run_privileged systemctl enable sddm.service >/dev/null 2>&1 || log_warn "Could not enable sddm.service automatically (run: sudo systemctl enable sddm.service)"
        fi
        if ! systemctl is-enabled bluetooth.service >/dev/null 2>&1; then
            run_privileged systemctl enable bluetooth.service >/dev/null 2>&1 || true
        fi
    fi

    success "Desktop defaults applied"
}

install_lunacons_theme() {
    log_info "Installing LunaCons icon theme..."

    local icons_source="$PROJECT_ROOT/../LunaCons"
    local temp_clone=false

    if [[ ! -d "$icons_source" && -f "$HOME/.local/share/icons/lunar-icons/index.theme" ]]; then
        log_info "LunaCons icon theme already installed at $HOME/.local/share/icons/lunar-icons"
        success "LunaCons icon theme ready"
        return 0
    fi

    if [[ ! -d "$icons_source" ]]; then
        log_info "LunaCons repository not found at $icons_source, cloning..."
        icons_source="/tmp/LunaCons"
        rm -rf "$icons_source"
        if ! command_exists git || ! git clone https://github.com/HaxTechs/LunaCons.git "$icons_source" >/dev/null 2>&1; then
            log_warn "Failed to clone LunaCons repository (skipping icon theme update)"
            return 0
        fi
        temp_clone=true
    fi

    if [[ ! -f "$icons_source/convert.py" ]]; then
        log_warn "LunaCons python installer not found at $icons_source/convert.py"
        return 0
    fi

    # Run the convert script to build and install the theme
    cd "$icons_source" || return 0
    log_info "Building and installing LunaCons theme..."
    if ! echo "y" | python3 convert.py . build >/dev/null 2>&1; then
        log_warn "Failed to build or install LunaCons theme (continuing)"
        cd - >/dev/null || true
        if [[ "$temp_clone" == "true" ]]; then
            rm -rf "$icons_source"
        fi
        return 0
    fi
    
    cd - >/dev/null || true

    if [[ "$temp_clone" == "true" ]]; then
        rm -rf "$icons_source"
    fi

    success "LunaCons icon theme installed"
}

configure_user_directories() {
    log_info "Configuring default user directories..."

    local standard_dirs=(
        "$HOME/Desktop"
        "$HOME/Documents"
        "$HOME/Downloads"
        "$HOME/Music"
        "$HOME/Pictures"
        "$HOME/Public"
        "$HOME/Templates"
        "$HOME/Videos"
    )
    local dir=""
    for dir in "${standard_dirs[@]}"; do
        mkdir -p "$dir" 2>/dev/null || true
    done

    if command_exists xdg-user-dirs-update; then
        xdg-user-dirs-update --force >/dev/null 2>&1 || log_warn "Could not refresh XDG user directories automatically"
    else
        log_warn "xdg-user-dirs-update is not available; skipping user-dir refresh"
    fi

    success "User directories configured"
}

configure_lunar_runtime() {
    log_info "Preparing Lunar runtime directories..."

    mkdir -p "$HOME/.config/lunar"
    mkdir -p "$HOME/.config/lunar-user"
    mkdir -p "$HOME/.local/state/lunar/generated/hypr/hyprland"
    mkdir -p "$HOME/.local/state/lunar/generated/hypr/hyprlock"
    mkdir -p "$HOME/.local/state/lunar/generated/quickshell"
    mkdir -p "$HOME/.local/state/lunar/generated/kitty"
    mkdir -p "$HOME/.local/state/lunar/generated/kde"

    local user_config_source="$PROJECT_ROOT/dots/.config/lunar/defaults.json"
    if [[ ! -f "$user_config_source" ]]; then
        user_config_source="$PROJECT_ROOT/dots/.config/lunar/config.json"
    fi
    local legacy_user_config="$HOME/.config/lunar/config.json"
    local user_config_target="$HOME/.config/lunar-user/config.json"

    if [[ -f "$legacy_user_config" && ! -f "$user_config_target" ]]; then
        cp "$legacy_user_config" "$user_config_target" || log_warn "Could not migrate Lunar user config from legacy path"
    elif [[ -f "$user_config_source" && ! -f "$user_config_target" ]]; then
        cp "$user_config_source" "$user_config_target" || log_warn "Could not seed Lunar user config"
    fi

    success "Lunar runtime prepared"
}

configure_monitors_fallback() {
    local monitors_lua="$HOME/.config/hypr/monitors.lua"
    if [[ ! -f "$monitors_lua" ]]; then
        log_info "Creating default Hyprland monitor config at $monitors_lua..."
        cat > "$monitors_lua" << 'EOF'
-- Default Hyprland monitor configuration (edit or overwrite with nwg-displays)
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})
EOF
        success "Default monitors.lua created"
    fi
}

configure_dolphin_places() {
    log_info "Configuring Dolphin places..."

    local places_file="$HOME/.local/share/user-places.xbel"

    if [[ -f "$places_file" ]]; then
        log_info "Existing Dolphin places found, leaving them untouched"
        return 0
    fi

    mkdir -p "$(dirname "$places_file")"

    cat > "$places_file" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE xbel>
<xbel xmlns:bookmark="http://www.freedesktop.org/standards/desktop-bookmarks" xmlns:kdepriv="http://www.kde.org/kdepriv" xmlns:mime="http://www.freedesktop.org/standards/shared-mime-info">
 <info>
  <metadata owner="http://www.kde.org">
   <kde_places_version>4</kde_places_version>
   <GroupState-Places-IsHidden>false</GroupState-Places-IsHidden>
   <GroupState-Remote-IsHidden>false</GroupState-Remote-IsHidden>
   <GroupState-Devices-IsHidden>false</GroupState-Devices-IsHidden>
   <GroupState-RemovableDevices-IsHidden>false</GroupState-RemovableDevices-IsHidden>
   <GroupState-Tags-IsHidden>false</GroupState-Tags-IsHidden>
   <withBaloo>true</withBaloo>
   <GroupState-SearchFor-IsHidden>false</GroupState-SearchFor-IsHidden>
   <GroupState-RecentlySaved-IsHidden>false</GroupState-RecentlySaved-IsHidden>
  </metadata>
 </info>
 <bookmark href="file://$HOME">
  <title>Home</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="user-home"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/0</ID>
    <isSystemItem>true</isSystemItem>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="file://$HOME/Documents">
  <title>Documents</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="folder-documents"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/1</ID>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="file://$HOME/Downloads">
  <title>Downloads</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="folder-download"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/2</ID>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="file://$HOME/Music">
  <title>Music</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="folder-music"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/3</ID>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="file://$HOME/Pictures">
  <title>Pictures</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="folder-pictures"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/4</ID>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="file://$HOME/Videos">
  <title>Videos</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="folder-videos"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/5</ID>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="trash:/">
  <title>Trash</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="user-trash"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/6</ID>
    <isSystemItem>true</isSystemItem>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="remote:/">
  <title>Network</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="folder-network"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/7</ID>
    <isSystemItem>true</isSystemItem>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="timeline:/today">
  <title>Modified Today</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="go-jump-today"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/8</ID>
    <isSystemItem>true</isSystemItem>
   </metadata>
  </info>
 </bookmark>
 <bookmark href="timeline:/yesterday">
  <title>Modified Yesterday</title>
  <info>
   <metadata owner="http://freedesktop.org">
    <bookmark:icon name="view-calendar-day"/>
   </metadata>
   <metadata owner="http://www.kde.org">
    <ID>1000/9</ID>
    <isSystemItem>true</isSystemItem>
   </metadata>
  </info>
 </bookmark>
</xbel>
EOF

    success "Dolphin places configured"
}

configure_hyprpm_plugins() {
    local plugin_bootstrap="$HOME/.config/hypr/hyprland/scripts/setup_plugins.sh"
    local hyprpm_cache_root="/var/cache/hyprpm"
    local hyprpm_user_cache="${hyprpm_cache_root}/${USER}"

    if [[ ! -x "$plugin_bootstrap" ]]; then
        log_warn "Hyprland plugin bootstrap script not found, skipping plugin setup"
        return 0
    fi

    if command_exists hyprpm; then
        log_info "Preparing Hyprland plugin cache ownership..."
        if [[ ! -d "$hyprpm_user_cache" || "$(stat -c '%U' "$hyprpm_user_cache" 2>/dev/null)" != "$USER" ]]; then
            run_privileged mkdir -p "$hyprpm_user_cache" >/dev/null 2>&1 || \
                log_warn "Could not create ${hyprpm_user_cache}"
            run_privileged chown -R "$USER:$USER" "$hyprpm_user_cache" >/dev/null 2>&1 || \
                log_warn "Could not assign ownership for ${hyprpm_user_cache}"
        fi
    fi

    log_info "Deferring Hyprland plugin compilation to first Hyprland login to keep install time sane"
    success "Hyprland plugins will bootstrap in the background on first login"
}

configure_brightness_controls() {
    log_info "Configuring brightness control access..."

    if ! command_exists brightnessctl && ! command_exists ddcutil; then
        log_warn "Brightness tooling is not installed yet, skipping brightness setup"
        return 0
    fi

    if command_exists getent && ! getent group i2c >/dev/null 2>&1; then
        run_privileged groupadd --system i2c >/dev/null 2>&1 || log_warn "Could not create i2c group automatically"
    fi

    if command_exists usermod; then
        local current_groups
        current_groups="$(id -nG "$USER" 2>/dev/null || true)"
        if [[ " $current_groups " != *" video "* || " $current_groups " != *" input "* ]]; then
            run_privileged usermod -aG video,input "$USER" >/dev/null 2>&1 || log_warn "Could not add $USER to video/input groups"
        fi
        if command_exists getent && getent group i2c >/dev/null 2>&1 && [[ " $current_groups " != *" i2c "* ]]; then
            run_privileged usermod -aG i2c "$USER" >/dev/null 2>&1 || log_warn "Could not add $USER to i2c group"
        fi
    fi

    if [[ -d /etc/modules-load.d && ! -f /etc/modules-load.d/i2c-dev.conf ]]; then
        printf 'i2c-dev\n' | run_privileged tee /etc/modules-load.d/i2c-dev.conf >/dev/null 2>&1 || \
            log_warn "Could not persist i2c-dev module loading"
    fi

    if command_exists modprobe && ! lsmod 2>/dev/null | grep -q '^i2c_dev'; then
        run_privileged modprobe i2c-dev >/dev/null 2>&1 || true
    fi

    success "Brightness controls configured"
}

ensure_colors_fallback() {
    local colors_lua="$HOME/.config/hypr/colors.lua"
    if [[ ! -f "$colors_lua" ]]; then
        log_warn "Creating fallback Hyprland colors at $colors_lua..."
        cat > "$colors_lua" << 'EOF'
-- Fallback Hyprland Color Table (replaced automatically by matugen)
return {
    primary                   = "rgb(deb8f7)",
    on_primary                = "rgb(402357)",
    primary_container         = "rgb(583a6f)",
    on_primary_container      = "rgb(f2daff)",
    secondary                 = "rgb(d1c1d9)",
    on_secondary              = "rgb(372c3f)",
    secondary_container       = "rgb(4e4256)",
    on_secondary_container    = "rgb(eeddf5)",
    tertiary                  = "rgb(f4b7bb)",
    on_tertiary               = "rgb(4c2529)",
    tertiary_container        = "rgb(663a3e)",
    on_tertiary_container     = "rgb(ffdadb)",
    surface                   = "rgb(161217)",
    on_surface                = "rgb(e8e0e8)",
    surface_variant           = "rgb(4b454d)",
    on_surface_variant        = "rgb(cdc3ce)",
    background                = "rgb(161217)",
    on_background             = "rgb(e8e0e8)",
    error                     = "rgb(ffb4ab)",
    outline                   = "rgb(968e98)",
    outline_variant           = "rgb(4b454d)",
    shadow                    = "rgb(000000)",
    scrim                     = "rgb(000000)",
}
EOF
    fi
}

configure_default_wallpaper() {
    log_info "Configuring default wallpaper and generating initial themes..."
    
    local default_wall="$PROJECT_ROOT/assets/wallpapers/lunar-default.jpg"
    local user_wall_dir="$HOME/Pictures/Wallpapers"
    local target_wall="$user_wall_dir/lunar-default.jpg"
    local matugen_cfg="$HOME/.config/matugen/config.toml"
    
    if [[ -f "$default_wall" ]]; then
        mkdir -p "$user_wall_dir"
        mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0" \
                 "$HOME/.config/qt5ct/colors" "$HOME/.config/qt6ct/colors" \
                 "$HOME/.local/share/color-schemes" "$HOME/.cache/lunar"
        cp "$default_wall" "$target_wall"
        
        if command_exists matugen; then
            log_info "Running matugen to generate initial color themes (starship, hyprland, etc)..."
            if ! matugen image "$target_wall" --mode dark --type scheme-expressive --source-color-index 0 -c "$matugen_cfg" >/dev/null 2>&1; then
                log_warn "Matugen theme generation failed"
            fi
        fi
        
        echo "$target_wall" > "$HOME/.cache/lunar/current-wallpaper"
        
        success "Default wallpaper configured"
    else
        log_warn "Default wallpaper image not found at $default_wall"
    fi

    ensure_colors_fallback
}

# Post-installation steps
post_installation() {
    log_info "Performing post-installation tasks..."
    
    # Create required directories
    mkdir -p "$HOME/Pictures/Screenshots" 2>/dev/null || true
    mkdir -p "$HOME/.local/share/applications" 2>/dev/null || true

    install_lunacons_theme
    configure_desktop_defaults
    configure_graphics_and_display_manager
    configure_user_directories
    configure_lunar_runtime
    configure_monitors_fallback
    configure_dolphin_places
    configure_brightness_controls
    configure_hyprpm_plugins
    configure_default_wallpaper
    
    log_info "Updating font cache..."
    fc-cache -fv >/dev/null 2>&1 || true
}

print_next_steps() {
    success "Installation complete!"
    echo ""
    echo "Next steps:"
    echo "1. Reboot or start SDDM, then select Hyprland"
    echo "2. Log out and back in once more if brightness controls need new group access"
    echo "3. Quickshell will start automatically with the session"
    echo "4. Press Super+D to open the launcher"
    echo ""
    echo "Installation log: $LOG_FILE"
    echo ""
    echo "For help: See docs/ or visit the GitHub repo"
}

# Run main function
main "$@"
