#!/bin/bash
# Essential user-facing dependencies

# Essential dependencies for LunarHitsNaturally
declare -A ESSENTIAL_DEPS=(
    ["rofi"]="Application launcher"
    ["thunar"]="File manager"
    ["matugen"]="Theme generator"
    ["kitty"]="Terminal emulator"
    ["nwg-displays"]="Monitor/Display manager"
)

# Get essential dependencies for current OS
get_essential_deps() {
    local os="$1"
    local deps=()

    case $os in
        "arch")
            deps=(
                "rofi" "nautilus" "matugen" "kitty" "nwg-displays"
            )
            ;;
        "fedora")
            deps=(
                "rofi" "nautilus" "matugen" "kitty" "nwg-displays"
            )
            ;;
        "debian")
            deps=(
                "rofi" "nautilus" "matugen" "kitty" "nwg-displays"
            )
            ;;
        *)
            log_warn "Essential dependencies not defined for $os"
            ;;
    esac

    echo "${deps[@]}"
}