#!/bin/bash
# Dependencies management module

# Source modular dependency files
source "$SCRIPT_DIR/scripts/dependencies/core.sh"
source "$SCRIPT_DIR/scripts/dependencies/optional.sh"
source "$SCRIPT_DIR/scripts/dependencies/essential.sh"
source "$SCRIPT_DIR/scripts/dependencies/aur.sh"
source "$SCRIPT_DIR/scripts/dependencies/build.sh"
source "$SCRIPT_DIR/scripts/dependencies/install.sh"

dependency_available() {
    local dep="$1"

    if package_installed "$dep"; then
        return 0
    fi

    command_exists "$dep"
}

# Check dependencies
check_dependencies() {
    log_info "Checking dependencies..."

    local missing_required=()
    local missing_optional=()
    local missing_essential=()
    local missing_custom=()

    # Check required dependencies
    local core_deps=($(get_core_deps "$(detect_os)"))
    for dep in "${core_deps[@]}"; do
        if ! dependency_available "$dep"; then
            missing_required+=("$dep")
        fi
    done

    # Check essential dependencies
    local essential_deps=($(get_essential_deps "$(detect_os)"))
    for dep in "${essential_deps[@]}"; do
        if ! dependency_available "$dep"; then
            missing_essential+=("$dep")
        fi
    done

    # Check optional dependencies
    local optional_deps=($(get_optional_deps "$(detect_os)"))
    for dep in "${optional_deps[@]}"; do
        if ! dependency_available "$dep"; then
            missing_optional+=("$dep")
        fi
    done

    # Check custom optional dependencies
    local custom_deps=($(read_optional_deps))
    for dep in "${custom_deps[@]}"; do
        if ! dependency_available "$dep"; then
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

    if [[ ${#missing_essential[@]} -gt 0 ]]; then
        log_warn "Missing essential dependencies: ${missing_essential[*]}"
        log_info "These are recommended for full functionality"
    else
        log_success "All essential dependencies found"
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

# Install custom optional dependencies
install_custom_dependencies() {
    local custom_deps=($(read_optional_deps))

    if [[ ${#custom_deps[@]} -eq 0 ]]; then
        log_info "No custom optional dependencies to install"
        return 0
    fi

    log_info "Installing ${#custom_deps[@]} custom optional dependencies..."

    local aur_helper=""
    local use_aur="false"

    # Check if we should use AUR
    if [[ $(detect_os) == "arch" ]]; then
        if aur_helper=$(check_aur); then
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

        if install_pkg "$dep" "$use_aur"; then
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
    local missing_essential=()

    if [[ "$os" == "arch" ]]; then
        log_info "Ensuring yay is installed for Arch-based dependency handling..."
        ensure_yay >/dev/null 2>&1 || log_warn "Failed to install yay automatically"
    fi

    # Check what we need to install
    local core_deps=($(get_core_deps "$os"))
    for dep in "${core_deps[@]}"; do
        if ! dependency_available "$dep"; then
            missing_required+=("$dep")
        fi
    done

    local essential_deps=($(get_essential_deps "$os"))
    for dep in "${essential_deps[@]}"; do
        if ! dependency_available "$dep"; then
            missing_essential+=("$dep")
        fi
    done

    # Combine required and essential for installation
    local all_required=("${missing_required[@]}" "${missing_essential[@]}")

    if [[ ${#all_required[@]} -eq 0 ]]; then
        log_info "All required and essential dependencies already installed"
        if [[ "$os" == "arch" ]]; then
            install_custom_dependencies
        fi
        return 0
    else
        log_info "Need to install: ${all_required[*]}"

        # Get confirmation for dependencies
        if [[ "$FORCE_INSTALL" != "true" ]]; then
            echo ""
            read -p "Install missing dependencies? (y/N): " -n 1 -r
            echo
            [[ ! $REPLY =~ ^[Yy]$ ]] && return 1
        fi
    fi

    # Install based on OS
    case $os in
        "arch")
            install_arch "${all_required[@]}"
            local arch_result=$?

            # Install custom optional dependencies for Arch
            if [[ $arch_result -eq 0 ]]; then
                install_custom_dependencies
            fi
            return $arch_result
            ;;
        "fedora")
            install_fedora "${all_required[@]}"
            ;;
        "debian")
            install_debian "${all_required[@]}"
            ;;
        *)
            log_error "Automatic dependency installation not supported for $os"
            log_info "Please install manually: ${all_required[*]}"
            return 1
            ;;
    esac
}

# Verify installation
verify_dependencies() {
    log_info "Verifying dependency installation..."

    local failed=()
    local core_deps=($(get_core_deps "$(detect_os)"))

    for dep in "${core_deps[@]}"; do
        if ! dependency_available "$dep"; then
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
