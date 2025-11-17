#!/bin/bash
# Dependencies management module

# Define dependency categories
declare -A REQUIRED_DEPS=(
    ["hyprland"]="Window Manager"
    ["hyprpaper"]="Wallpaper Manager"
    ["hypridle"]="Idle Daemon"
    ["hyprlock"]="Screen Lock"
)

declare -A OPTIONAL_DEPS=(
    ["ags"]="Widget System (recommended)"
    ["matugen"]="Theme Generator (recommended)"
    ["grim"]="Screenshot Tool"
    ["slurp"]="Region Selection"
    ["wl-clipboard"]="Clipboard Manager"
    ["playerctl"]="Media Controller"
    ["pamixer"]="Audio Mixer"
    ["brightnessctl"]="Brightness Control"
    ["fuzzel"]="Application Launcher"
    ["rofi"]="Alternative Launcher"
)

# AUR helpers
declare -A AUR_HELPERS=(
    ["yay"]="Yay AUR Helper"
    ["paru"]="Paru AUR Helper"
)

# Check if AUR helper is available
check_aur_helper() {
    log_info "Checking for AUR helper..."
    
    for helper in "${!AUR_HELPERS[@]}"; do
        if command_exists "$helper"; then
            log_success "Found AUR helper: $helper"
            echo "$helper"
            return 0
        fi
    done
    
    log_warn "No AUR helper found (yay or paru)"
    return 1
}

# Setup yay if no AUR helper is available
setup_yay_aur_helper() {
    log_info "Setting up yay AUR helper..."
    
    # Check if we're on Arch Linux
    if [[ $(detect_os) != "arch" ]]; then
        log_warn "AUR helpers are only available on Arch Linux"
        return 1
    fi
    
    # Check if build tools are available
    if ! command_exists git || ! command_exists make; then
        log_info "Installing build tools..."
        sudo pacman -S --noconfirm git base-devel || {
            log_error "Failed to install build tools"
            return 1
        }
    fi
    
    # Clone and build yay
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"
    
    log_info "Cloning yay from GitHub..."
    if git clone https://aur.archlinux.org/yay.git; then
        cd yay
        log_info "Building yay package..."
        if makepkg -si --noconfirm; then
            cd /
            rm -rf "$temp_dir"
            log_success "yay AUR helper installed successfully"
            echo "yay"
            return 0
        else
            log_error "Failed to build yay"
            cd /
            rm -rf "$temp_dir"
            return 1
        fi
    else
        log_error "Failed to clone yay repository"
        cd /
        rm -rf "$temp_dir"
        return 1
    fi
}

# Get or setup AUR helper
get_aur_helper() {
    local aur_helper=""
    
    # Check for existing AUR helper
    if aur_helper=$(check_aur_helper); then
        echo "$aur_helper"
        return 0
    fi
    
    # Offer to setup yay
    log_info "No AUR helper found. Would you like to setup yay?"
    
    if [[ "$FORCE_INSTALL" == "true" ]]; then
        log_info "Force installing yay..."
        setup_yay_aur_helper && echo "yay"
        return $?
    else
        echo ""
        read -p "Setup yay AUR helper? (recommended for full package support) (y/N): " -n 1 -r
        echo
        
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            setup_yay_aur_helper && echo "yay"
            return $?
        else
            log_info "Skipping AUR helper setup"
            return 1
        fi
    fi
}

# Read optional dependencies from file
read_optional_dependencies() {
    local deps_file="$(dirname "$SCRIPT_DIR")/scripts/optional-dependencies.txt"
    local dependencies=()
    
    if [[ ! -f "$deps_file" ]]; then
        log_debug "Optional dependencies file not found: $deps_file"
        echo ""
        return 0
    fi
    
    log_info "Reading optional dependencies from file..."
    
    while IFS= read -r line; do
        # Skip empty lines and comments
        [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
        
        # Clean the line (remove leading/trailing whitespace)
        local clean_line=$(echo "$line" | xargs)
        
        # Skip if empty after cleaning
        [[ -z "$clean_line" ]] && continue
        
        dependencies+=("$clean_line")
        log_debug "Added optional dependency: $clean_line"
    done < "$deps_file"
    
    if [[ ${#dependencies[@]} -gt 0 ]]; then
        log_info "Found ${#dependencies[@]} optional dependencies in file"
    else
        log_info "No optional dependencies found in file"
    fi
    
    # Print array elements separated by newlines
    printf '%s\n' "${dependencies[@]}"
}

# Check dependencies
check_dependencies() {
    log_info "Checking dependencies..."
    
    local missing_required=()
    local missing_optional=()
    local missing_custom=()
    
    # Check required dependencies
    for dep in "${!REQUIRED_DEPS[@]}"; do
        if ! command_exists "$dep"; then
            missing_required+=("$dep")
        fi
    done
    
    # Check optional dependencies
    for dep in "${!OPTIONAL_DEPS[@]}"; do
        if ! command_exists "$dep"; then
            missing_optional+=("$dep")
        fi
    done
    
    # Check custom optional dependencies
    local custom_deps=($(read_optional_dependencies))
    for dep in "${custom_deps[@]}"; do
        if ! command_exists "$dep"; then
            missing_custom+=("$dep")
        fi
    done
    
    # Report results
    if [[ ${#missing_required[@]} -eq 0 ]]; then
        log_success "All required dependencies found"
    else
        log_error "Missing required dependencies: ${missing_required[*]}"
        return 1
    fi
    
    if [[ ${#missing_optional[@]} -gt 0 ]]; then
        log_warn "Missing optional dependencies: ${missing_optional[*]}"
        log_info "These can be installed later or the setup will use fallbacks"
    else
        log_success "All optional dependencies found"
    fi
    
    if [[ ${#missing_custom[@]} -gt 0 ]]; then
        log_info "Missing custom optional dependencies: ${missing_custom[*]}"
        log_info "These will be installed if AUR helper is available"
    fi
    
    return 0
}

# Install package using available methods
install_package_arch() {
    local package="$1"
    local use_aur="$2"
    
    # Try pacman first
    if sudo pacman -S --noconfirm "$package" 2>/dev/null; then
        log_success "Installed $package via pacman"
        return 0
    fi
    
    # If AUR is enabled and available, try AUR
    if [[ "$use_aur" == "true" ]]; then
        local aur_helper=""
        if aur_helper=$(get_aur_helper); then
            log_info "Trying to install $package from AUR using $aur_helper..."
            
            if $aur_helper -S --noconfirm "$package" 2>/dev/null; then
                log_success "Installed $package from AUR using $aur_helper"
                return 0
            else
                log_warn "Failed to install $package from AUR"
            fi
        fi
    fi
    
    log_warn "Failed to install $package"
    return 1
}

# Install custom optional dependencies
install_custom_dependencies() {
    local custom_deps=($(read_optional_dependencies))
    
    if [[ ${#custom_deps[@]} -eq 0 ]]; then
        log_info "No custom optional dependencies to install"
        return 0
    fi
    
    log_info "Installing ${#custom_deps[@]} custom optional dependencies..."
    
    local aur_helper=""
    local use_aur="false"
    
    # Check if we should use AUR
    if [[ $(detect_os) == "arch" ]]; then
        if aur_helper=$(check_aur_helper); then
            use_aur="true"
            log_info "Using AUR helper: $aur_helper for custom dependencies"
        else
            log_warn "AUR helper not available, custom dependencies will use pacman only"
        fi
    fi
    
    local installed_count=0
    local failed_count=0
    
    for dep in "${custom_deps[@]}"; do
        log_info "Installing: $dep"
        
        if install_package_arch "$dep" "$use_aur"; then
            installed_count=$((installed_count + 1))
        else
            failed_count=$((failed_count + 1))
        fi
    done
    
    log_info "Custom dependencies installation complete: $installed_count succeeded, $failed_count failed"
    
    if [[ $failed_count -gt 0 ]]; then
        log_warn "$failed_count custom dependencies failed to install"
        log_info "You can manually install them later or check if they're available in your repositories"
    fi
}

# Install dependencies
install_dependencies() {
    if [[ "$SKIP_DEPS" == "true" ]]; then
        log_info "Skipping dependency installation (--skip-deps specified)"
        return 0
    fi
    
    log_info "Installing dependencies..."
    
    local os=$(detect_os)
    local missing_required=()
    
    # Re-check what we need to install
    for dep in "${!REQUIRED_DEPS[@]}"; do
        if ! command_exists "$dep"; then
            missing_required+=("$dep")
        fi
    done
    
    if [[ ${#missing_required[@]} -eq 0 ]]; then
        log_info "All required dependencies already installed"
    else
        log_info "Need to install required: ${missing_required[*]}"
        
        # Get confirmation for required dependencies
        if [[ "$FORCE_INSTALL" != "true" ]]; then
            echo ""
            read -p "Install missing required dependencies? (y/N): " -n 1 -r
            echo
            [[ ! $REPLY =~ ^[Yy]$ ]] && return 1
        fi
    fi
    
    # Install based on OS
    case $os in
        "arch")
            install_arch_deps "${missing_required[@]}"
            local arch_result=$?
            
            # Install custom optional dependencies for Arch
            if [[ $arch_result -eq 0 ]]; then
                install_custom_dependencies
            fi
            return $arch_result
            ;;
        "fedora")
            install_fedora_deps "${missing_required[@]}"
            ;;
        "debian")
            install_debian_deps "${missing_required[@]}"
            ;;
        *)
            log_error "Automatic dependency installation not supported for $os"
            log_info "Please install manually: ${missing_required[*]}"
            return 1
            ;;
    esac
}

# Install Arch Linux dependencies
install_arch_deps() {
    local deps=("$@")
    
    log_info "Installing dependencies on Arch Linux..."
    
    # Update package database
    if ! sudo pacman -Sy --noconfirm; then
        log_error "Failed to update package database"
        return 1
    fi
    
    # Install Hyprland and related packages (required)
    local hyprland_deps=(
        "hyprland" "hyprpaper" "hypridle" "hyprlock"
        "wlroots" "wayland" "wayland-protocols"
    )
    
    # Only install missing required dependencies
    local missing_hyprland=()
    for dep in "${hyprland_deps[@]}"; do
        if ! command_exists "${dep}" && [[ ! -f "/usr/bin/${dep}" ]]; then
            missing_hyprland+=("$dep")
        fi
    done
    
    if [[ ${#missing_hyprland[@]} -gt 0 ]]; then
        log_info "Installing missing required packages: ${missing_hyprland[*]}"
        if ! sudo pacman -S --noconfirm "${missing_hyprland[@]}"; then
            log_error "Failed to install required Hyprland dependencies"
            return 1
        fi
    else
        log_info "All required Hyprland packages already installed"
    fi
    
    # Install optional dependencies
    local optional_deps=()
    for dep in "${!OPTIONAL_DEPS[@]}"; do
        if ! command_exists "$dep"; then
            # Map package names for Arch
            case $dep in
                "ags") optional_deps+=("ags") ;;
                "matugen") optional_deps+=("matugen") ;;
                "grim") optional_deps+=("grim") ;;
                "slurp") optional_deps+=("slurp") ;;
                "wl-clipboard") optional_deps+=("wl-clipboard") ;;
                "playerctl") optional_deps+=("playerctl") ;;
                "pamixer") optional_deps+=("pamixer") ;;
                "brightnessctl") optional_deps+=("brightnessctl") ;;
                "fuzzel") optional_deps+=("fuzzel") ;;
                "rofi") optional_deps+=("rofi") ;;
            esac
        fi
    done
    
    if [[ ${#optional_deps[@]} -gt 0 ]]; then
        log_info "Installing ${#optional_deps[@]} optional dependencies..."
        if sudo pacman -S --noconfirm "${optional_deps[@]}"; then
            log_success "Optional dependencies installed successfully"
        else
            log_warn "Some optional dependencies failed to install"
        fi
    else
        log_info "All optional dependencies already installed"
    fi
    
    success "Arch Linux dependency installation completed"
    return 0
}

# Install Fedora dependencies
install_fedora_deps() {
    local deps=("$@")
    
    log_info "Installing dependencies on Fedora..."
    
    # Enable repositories if needed
    sudo dnf install -y wayland-devel wlroots-devel || true
    
    # Install dependencies
    local dnf_deps=(
        "hyprland" "hyprland-wayland" "hyprpaper"
        "hypridle" "hyprlock"
    )
    
    sudo dnf install -y "${dnf_deps[@]}" || {
        log_error "Failed to install dependencies via dnf"
        log_info "You may need to enable copr or rawhide repository"
        return 1
    }
    
    success "Dependencies installed successfully"
}

# Install Debian dependencies
install_debian_deps() {
    local deps=("$@")
    
    log_info "Installing dependencies on Debian..."
    
    # Update package lists
    sudo apt update
    
    # Install dependencies
    # Note: Hyprland may not be in stable Debian repos
    local apt_deps=(
        "wayland" "wlroots" "libwlroots-dev"
        "grim" "slurp" "wl-clipboard"
        "playerctl" "pulseaudio-utils" "brightnessctl"
    )
    
    sudo apt install -y "${apt_deps[@]}" || log_warn "Some dependencies failed to install"
    
    log_warn "Hyprland may need to be compiled from source or installed from experimental repos"
    
    success "Basic dependencies installed"
}

# Verify installation
verify_dependencies() {
    log_info "Verifying dependency installation..."
    
    local failed=()
    
    for dep in "${!REQUIRED_DEPS[@]}"; do
        if ! command_exists "$dep"; then
            failed+=("$dep")
        fi
    done
    
    if [[ ${#failed[@]} -eq 0 ]]; then
        log_success "All dependencies verified"
        return 0
    else
        log_error "Verification failed for: ${failed[*]}"
        return 1
    fi
}