#!/bin/bash
# AUR helper management

# Supported AUR helpers in preference order
AUR_HELPERS=("yay" "paru")

# Check if AUR helper is available
check_aur() {
    log_info "Checking for AUR helper..." >&2

    local helper=""
    for helper in "${AUR_HELPERS[@]}"; do
        if command_exists "$helper"; then
            log_success "Found AUR helper: $helper" >&2
            echo "$helper"
            return 0
        fi
    done

    log_warn "No AUR helper found (yay or paru)" >&2
    return 1
}

# Setup yay if no AUR helper is available
setup_yay() {
    log_info "Setting up yay AUR helper..." >&2

    if command_exists yay; then
        log_success "yay is already installed" >&2
        echo "yay"
        return 0
    fi

    # Check if we're on Arch Linux
    if [[ $(detect_os) != "arch" ]]; then
        log_warn "AUR helpers are only available on Arch Linux" >&2
        return 1
    fi

    log_info "Installing yay build prerequisites..." >&2
    sudo pacman -S --needed --noconfirm base-devel git || {
        log_error "Failed to install yay build prerequisites" >&2
        return 1
    }

    # Clone and build yay
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"

    log_info "Cloning yay from GitHub..." >&2
    if git clone https://aur.archlinux.org/yay.git; then
        cd yay
        log_info "Building yay package..." >&2
        if makepkg -si --noconfirm; then
            cd /
            rm -rf "$temp_dir"
            log_success "yay AUR helper installed successfully" >&2
            echo "yay"
            return 0
        else
            log_error "Failed to build yay" >&2
            cd /
            rm -rf "$temp_dir"
            return 1
        fi
    else
        log_error "Failed to clone yay repository" >&2
        cd /
        rm -rf "$temp_dir"
        return 1
    fi
}

# Ensure yay exists even if another AUR helper is already present
ensure_yay() {
    if command_exists yay; then
        echo "yay"
        return 0
    fi

    setup_yay
}

# Get or setup AUR helper
get_aur_helper() {
    local aur_helper=""

    if command_exists yay; then
        echo "yay"
        return 0
    fi

    # Check for existing AUR helper
    if aur_helper=$(check_aur); then
        echo "$aur_helper"
        return 0
    fi

    # Offer to setup yay
    log_info "No AUR helper found. Would you like to setup yay?" >&2

    if [[ "$FORCE_INSTALL" == "true" ]]; then
        log_info "Force installing yay..." >&2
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
            log_info "Skipping AUR helper setup" >&2
            return 1
        fi
    fi
}
