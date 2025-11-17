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
source "$SCRIPT_DIR/scripts/modules/themes.sh"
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
    
    # Install themes
    install_themes
    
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
    THEME="default"
    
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
            --theme)
                THEME="$2"
                shift 2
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
    --theme NAME     Install specific theme (default|diablo|material)
    --help           Show this help message

Examples:
    $0                          # Standard installation
    $0 --skip-deps              # Skip dependency installation
    $0 --theme diablo           # Install with diablo theme
    $0 --force --theme material # Force install material theme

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
            if ! rsync -av --exclude='.*' "$config_source/" "$target_dir/"; then
                log_error "Failed to copy configuration files with rsync"
                return 1
            fi
        else
            if ! cp -r "$config_source"/* "$target_dir/"; then
                log_error "Failed to copy configuration files"
                return 1
            fi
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

# Post-installation steps
post_installation() {
    log_info "Performing post-installation tasks..."
    
    # Create required directories
    mkdir -p "$HOME/Pictures/Screenshots" 2>/dev/null || true
    mkdir -p "$HOME/.local/share/applications" 2>/dev/null || true
    
    # Generate initial theme if wallpaper exists
    if [ -f "$HOME/.config/hypr/wallpaper.png" ]; then
        log_info "Generating initial theme from wallpaper..."
        matugen image "$HOME/.config/hypr/wallpaper.png" 2>/dev/null || log_warn "Theme generation failed, continuing..."
    fi
    
    success "Installation complete!"
    echo ""
    echo "Next steps:"
    echo "1. Log out and select Hyprland from your display manager"
    echo "2. Or run: Hyprland"
    echo "3. Press Super+D to open the launcher"
    echo ""
    echo "Installation log: $LOG_FILE"
    echo ""
    echo "For help: See docs/ or visit the GitHub repo"
}

# Run main function
main "$@"