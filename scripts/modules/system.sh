#!/bin/bash
# System utilities module

# Detect operating system
detect_os() {
    if [[ -f /etc/arch-release ]]; then
        echo "arch"
    elif [[ -f /etc/fedora-release ]]; then
        echo "fedora"
    elif [[ -f /etc/debian_version ]]; then
        echo "debian"
    elif [[ -f /etc/opensuse-release ]]; then
        echo "opensuse"
    else
        echo "unknown"
    fi
}

# Get architecture
get_architecture() {
    uname -m
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check if package is installed (distro-specific)
package_installed() {
    local package="$1"
    local os=$(detect_os)
    
    case $os in
        "arch")
            pacman -Q "$package" >/dev/null 2>&1
            ;;
        "fedora")
            rpm -q "$package" >/dev/null 2>&1
            ;;
        "debian")
            dpkg -l "$package" >/dev/null 2>&1
            ;;
        *)
            command_exists "$package"
            ;;
    esac
}

# Install package (distro-specific)
install_package() {
    local package="$1"
    local os=$(detect_os)
    
    case $os in
        "arch")
            sudo pacman -S --noconfirm "$package"
            ;;
        "fedora")
            sudo dnf install -y "$package"
            ;;
        "debian")
            sudo apt-get update && sudo apt-get install -y "$package"
            ;;
        "opensuse")
            sudo zypper install -y "$package"
            ;;
        *)
            log_error "Unsupported distribution: $os"
            return 1
            ;;
    esac
}

# Check system requirements
check_system_requirements() {
    log_info "Checking system requirements..."
    
    local os=$(detect_os)
    local arch=$(get_architecture)
    
    log_info "Detected OS: $os"
    log_info "Architecture: $arch"
    
    if [[ "$os" == "unknown" ]]; then
        if [[ "$FORCE_INSTALL" != "true" ]]; then
            log_warn "Unsupported distribution detected"
            read -p "Continue anyway? (y/N): " -n 1 -r
            echo
            [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
        else
            log_warn "Unsupported distribution, continuing with force install"
        fi
    fi
    
    # Check for required tools
    local required_tools=("bash" "mkdir" "cp" "rm")
    for tool in "${required_tools[@]}"; do
        if ! command_exists "$tool"; then
            error "Required tool '$tool' not found"
        fi
    done
    
    # Check disk space (require at least 100MB)
    local available_space=$(df "$HOME" | awk 'NR==2 {print $4}')
    if [[ $available_space -lt 102400 ]]; then  # 100MB in KB
        log_warn "Low disk space detected: ${available_space}KB available"
        if [[ "$FORCE_INSTALL" != "true" ]]; then
            read -p "Continue anyway? (y/N): " -n 1 -r
            echo
            [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
        fi
    fi
    
    success "System requirements check passed"
}

# Get available display server
get_display_server() {
    if [[ -n "$WAYLAND_DISPLAY" ]]; then
        echo "wayland"
    elif [[ -n "$DISPLAY" ]]; then
        echo "x11"
    else
        echo "none"
    fi
}

# Check if running in container
is_container() {
    [[ -f /.dockerenv ]] || grep -q docker /proc/1/cgroup 2>/dev/null
}

# Get package manager
get_package_manager() {
    if command_exists pacman; then
        echo "pacman"
    elif command_exists dnf; then
        echo "dnf"
    elif command_exists apt; then
        echo "apt"
    elif command_exists zypper; then
        echo "zypper"
    else
        echo "none"
    fi
}