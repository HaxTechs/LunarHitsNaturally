#!/bin/bash
# Essential user-facing dependencies

# Essential dependencies for LunarHitsNaturally
declare -A ESSENTIAL_DEPS=(
    ["rofi"]="Application launcher"
    ["thunar"]="File manager"
    ["matugen"]="Theme generator"
    ["kitty"]="Terminal emulator"
    ["nwg-displays"]="Monitor/Display manager"
    ["grim"]="Screenshot tool"
    ["slurp"]="Area Selection"
    ["wl-clipboard"]="Clipboard tool"
    ["wf-recorder"]="Screen Recorder"
    ["swappy"]="Screenshot editing tool"
    ["ffmpeg"]="Gif conversion"
    ["notify-send"]="Notifications"
    ["jq"]="Json parsing"
    ["swww"]="Wallpaper switching tool"
    ["imagemagick"]="Image processing tools"
    ["sass"]="scss generator"
    ["cliphist"]="Clipboard manager"
    ["xdg-desktop-portal"]="Portal for Wayland apps "
    ["xdg-desktop-portal-kde"]="KDE Plasma portal backend"

)

# Get essential dependencies for current OS
get_essential_deps() {
    local os="$1"
    local deps=()

    case $os in
        "arch")
            deps=(
                "swww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder" "swappy" "ffmpeg" "notify-send" "jq" "imagemagick" "sass" "cliphist" "xdg-desktop-portal" "xdg-desktop-portal-kde"
            )
            ;;
        "fedora")
            deps=(
                "swww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder"  "swappy" "ffmpeg" "notify-send" "jq" "imagemagick" "sass" "cliphist" "xdg-desktop-portal" "xdg-desktop-portal-kde"
            )
            ;;
        "debian")
            deps=(
               "swww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder"  "swappy" "notify-send" "ffmpeg" "jq" "imagemagick" "sass" "cliphist" "xdg-desktop-portal" "xdg-desktop-portal-kde"
            )
            ;;
        *)
            log_warn "Essential dependencies not defined for $os"
            ;;
    esac

    echo "${deps[@]}"
}