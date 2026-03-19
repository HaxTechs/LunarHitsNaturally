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
source "$SCRIPT_DIR/scripts/modules/validation.sh"

main() {
    clear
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

    # Validate installation
    validate_installation
    
    # Generate final report
    log_installation_summary
    
    # Final steps
    post_installation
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
    
    # Install AGS dependencies if AGS config exists
    if [[ -d "$HOME/.config/ags" ]]; then
        log_info "Installing AGS dependencies..."
        cd "$HOME/.config/ags"
        
        if command_exists npm; then
            npm install || log_warn "npm install failed"
        elif command_exists pnpm; then
            pnpm install || log_warn "pnpm install failed"
        elif command_exists yarn; then
            yarn install || log_warn "yarn install failed"
        else
            log_warn "No Node.js package manager found, skipping AGS dependencies"
        fi
        
        success "AGS dependencies installation completed"
    fi
    
    # Set correct permissions for scripts
    find "$HOME/.config/hypr" -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true
    
    log_info "Configuration installation completed"
}

configure_desktop_defaults() {
    log_info "Applying desktop defaults..."

    if command_exists gsettings; then
        gsettings set org.gnome.desktop.interface color-scheme "prefer-dark" >/dev/null 2>&1 || true
        gsettings set org.gnome.desktop.interface gtk-theme "Adwaita" >/dev/null 2>&1 || true
    fi

    if command_exists xdg-mime; then
        xdg-mime default org.kde.dolphin.desktop inode/directory application/x-gnome-saved-search >/dev/null 2>&1 || true
    fi

    if command_exists systemctl; then
        sudo systemctl enable sddm.service >/dev/null 2>&1 || log_warn "Could not enable sddm.service automatically"
        sudo systemctl enable bluetooth.service >/dev/null 2>&1 || true
    fi

    success "Desktop defaults applied"
}

# Post-installation steps
post_installation() {
    log_info "Performing post-installation tasks..."
    
    # Create required directories
    mkdir -p "$HOME/Pictures/Screenshots" 2>/dev/null || true
    mkdir -p "$HOME/.local/share/applications" 2>/dev/null || true

    configure_desktop_defaults
    
    success "Installation complete!"
    echo ""
    echo "Next steps:"
    echo "1. Reboot or start SDDM, then select Hyprland"
    echo "2. AGS will start automatically with the session"
    echo "3. Press Super+D to open the launcher"
    echo ""
    echo "Installation log: $LOG_FILE"
    echo ""
    echo "For help: See docs/ or visit the GitHub repo"
}

# Run main function
main "$@"
