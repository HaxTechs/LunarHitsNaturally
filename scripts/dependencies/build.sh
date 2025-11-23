#!/bin/bash
# Source build functions

# Build wlroots from source as fallback
build_wlroots() {
    log_info "Building wlroots from source..."

    # Check for build dependencies
    local build_deps=("git" "meson" "ninja" "wayland-protocols" "libdrm" "libxkbcommon" "pixman" "libinput" "libxcb" "xcb-util-wm" "xcb-util-renderutil")
    local missing_deps=()

    for dep in "${build_deps[@]}"; do
        if ! pacman -Q "$dep" &>/dev/null; then
            missing_deps+=("$dep")
        fi
    done

    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        log_info "Installing build dependencies: ${missing_deps[*]}"
        if ! sudo pacman -S --noconfirm "${missing_deps[@]}"; then
            log_error "Failed to install build dependencies for wlroots"
            return 1
        fi
    fi

    # Create temp directory
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"

    # Clone wlroots
    log_info "Cloning wlroots repository..."
    if ! git clone https://github.com/swaywm/wlroots.git; then
        log_error "Failed to clone wlroots repository"
        cd /
        rm -rf "$temp_dir"
        return 1
    fi

    cd wlroots

    # Setup build
    log_info "Setting up wlroots build..."
    if ! meson setup build -Dwerror=false -Dexamples=false; then
        log_error "Failed to setup wlroots build with meson"
        cd /
        rm -rf "$temp_dir"
        return 1
    fi

    # Build and install
    log_info "Building and installing wlroots..."
    if ! ninja -C build install; then
        log_error "Failed to build and install wlroots"
        cd /
        rm -rf "$temp_dir"
        return 1
    fi

    # Cleanup
    cd /
    rm -rf "$temp_dir"

    log_success "wlroots built and installed from source"
    return 0
}