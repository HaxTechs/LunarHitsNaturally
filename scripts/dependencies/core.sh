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

# Get core dependencies for current OS
get_core_deps() {
    local os="$1"
    local deps=()

    case $os in
        "arch")
            deps=(
                "aylurs-gtk-shell-git" "libastal-meta"
                "hyprland" "hyprpaper" "hypridle" "hyprlock"
                "libgtop" "libadwaita" "libsoup3" "glib-networking" "gtk4-layer-shell"
                "gvfs"
                "git" "meson" "cmake" "cpio"
                "xdg-desktop-portal" "xdg-desktop-portal-hyprland"
                "pipewire" "pipewire-pulse" "pipewire-audio" "pipewire-alsa"
                "wireplumber"
                "bluez" "bluez-utils"
                "alsa-ucm-conf" "sof-firmware"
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
                "hyprland" "xdg-desktop-portal" "libgtop2-dev"
            )
            ;;
        *)
            log_error "Core dependencies not defined for $os"
            return 1
            ;;
    esac

    echo "${deps[@]}"
}
