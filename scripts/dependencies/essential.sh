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

)

# Get essential dependencies for current OS
get_essential_deps() {
    local os="$1"
    local deps=()

    case $os in
        "arch")
            deps=(
                "swww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder" "swappy" "ffmpeg" "notify-send" "jq" "imagemagick" "sass" "cliphist"
            )
            ;;
        "fedora")
            deps=(
                "swww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder"  "swappy" "ffmpeg" "notify-send" "jq" "imagemagick" "sass" "cliphist"
            )
            ;;
        "debian")
            deps=(
               "swww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder"  "swappy" "notify-send" "ffmpeg" "jq" "imagemagick" "sass" "cliphist"
            )
            ;;
        *)
            log_warn "Essential dependencies not defined for $os"
            ;;
    esac

    echo "${deps[@]}"
}