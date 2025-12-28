#!/bin/bash
# Core Hyprland dependencies

# Required dependencies for LunarHitsNaturally
declare -A REQUIRED_DEPS=(
    ["hyprland"]="Window Manager"
    ["hyprpaper"]="Wallpaper Manager"
    ["hypridle"]="Idle Daemon"
    ["hyprlock"]="Screen Lock"
    ["libgtop"]="System Information Library"
)

# Core packages that need special handling
declare -A CORE_DEPS=(
    ["wlroots"]="Wayland compositor library"
    ["wayland"]="Wayland protocol"
    ["wayland-protocols"]="Wayland protocol extensions"
)

# Get core dependencies for current OS
get_core_deps() {
    local os="$1"
    local deps=()

    case $os in
        "arch")
            deps=(
                "hyprland" "hyprpaper" "hypridle" "hyprlock"
                "wlroots" "wayland" "wayland-protocols" "libgtop"
            )
            ;;
        "fedora")
            deps=(
                "hyprland" "hyprland-wayland" "hyprpaper"
                "hypridle" "hyprlock" "libgtop"
            )
            ;;
        "debian")
            deps=(
                "wayland" "wlroots" "libwlroots-dev" "libgtop2-dev"
            )
            ;;
        *)
            log_error "Core dependencies not defined for $os"
            return 1
            ;;
    esac

    echo "${deps[@]}"
}