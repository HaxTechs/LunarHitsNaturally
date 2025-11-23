#!/bin/bash
# Package installation functions

# Install package using available methods
install_pkg() {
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

# Install Arch Linux dependencies
install_arch() {
    local deps=("$@")

    log_info "Installing dependencies on Arch Linux..."

    # Update package database
    if ! sudo pacman -Sy --noconfirm; then
        log_error "Failed to update package database"
        return 1
    fi

    # Get AUR helper
    local aur_helper=""
    local use_aur="false"
    if aur_helper=$(check_aur); then
        use_aur="true"
    fi

    # Install packages with fallback logic
    local failed_pkgs=()
    for package in "${deps[@]}"; do
        if [[ "$package" == "wlroots" ]]; then
            # Special handling for wlroots: pacman -> AUR -> source build
            if ! sudo pacman -S --noconfirm "$package" 2>/dev/null; then
                if [[ "$use_aur" == "true" ]]; then
                    log_info "Trying to install wlroots from AUR..."
                    if ! $aur_helper -S --noconfirm "$package" 2>/dev/null; then
                        log_info "AUR install failed, building wlroots from source..."
                        if ! build_wlroots; then
                            failed_pkgs+=("$package")
                        fi
                    else
                        log_success "Installed wlroots from AUR"
                    fi
                else
                    log_info "No AUR helper, building wlroots from source..."
                    if ! build_wlroots; then
                        failed_pkgs+=("$package")
                    fi
                fi
            else
                log_success "Installed wlroots via pacman"
            fi
        else
            # Regular packages: try pacman, then AUR if available
            if ! install_pkg "$package" "$use_aur"; then
                failed_pkgs+=("$package")
            fi
        fi
    done

    if [[ ${#failed_pkgs[@]} -gt 0 ]]; then
        log_error "Failed to install packages: ${failed_pkgs[*]}"
        return 1
    fi

    log_success "Arch Linux dependency installation completed"
    return 0
}

# Install Fedora dependencies
install_fedora() {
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

    log_success "Dependencies installed successfully"
}

# Install Debian dependencies
install_debian() {
    local deps=("$@")

    log_info "Installing dependencies on Debian..."

    # Update package lists
    sudo apt update

    # Install dependencies
    local apt_deps=(
        "wayland" "wlroots" "libwlroots-dev"
        "grim" "slurp" "wl-clipboard"
        "playerctl" "pulseaudio-utils" "brightnessctl"
    )

    sudo apt install -y "${apt_deps[@]}" || log_warn "Some dependencies failed to install"

    log_warn "Hyprland may need to be compiled from source or installed from experimental repos"
    log_success "Basic dependencies installed"
}