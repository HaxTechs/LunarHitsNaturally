#!/bin/bash
# AUR helper management

# AUR helpers
declare -A AUR_HELPERS=(
    ["yay"]="Yay AUR Helper"
    ["paru"]="Paru AUR Helper"
)

# Check if AUR helper is available
check_aur() {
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
setup_yay() {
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
    if aur_helper=$(check_aur); then
        echo "$aur_helper"
        return 0
    fi

    # Offer to setup yay
    log_info "No AUR helper found. Would you like to setup yay?"

    if [[ "$FORCE_INSTALL" == "true" ]]; then
        log_info "Force installing yay..."
        setup_yay && echo "yay"
        return $?
    else
        echo ""
        read -p "Setup yay AUR helper? (recommended for full package support) (y/N): " -n 1 -r
        echo

        if [[ $REPLY =~ ^[Yy]$ ]]; then
            setup_yay && echo "yay"
            return $?
        else
            log_info "Skipping AUR helper setup"
            return 1
        fi
    fi
}