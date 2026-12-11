#!/bin/bash
# Essential user-facing dependencies

# Essential dependencies for LunarHitsNaturally
declare -A ESSENTIAL_DEPS=(
    ["rofi"]="Application launcher"
    ["dolphin"]="File manager"
    ["gwenview"]="Image viewer"
    ["ark"]="Archive manager"
    ["breeze"]="KDE widget theme"
    ["matugen"]="Theme generator"
    ["brightnessctl"]="Brightness control"
    ["ddcutil"]="External monitor brightness control"
    ["playerctl"]="Media controller"
    ["kitty"]="Terminal emulator"
    ["nwg-displays"]="Monitor/Display manager"
    ["grim"]="Screenshot tool"
    ["slurp"]="Area Selection"
    ["hyprpicker"]="Screen color picker"
    ["wl-clipboard"]="Clipboard tool"
    ["wf-recorder"]="Screen Recorder"
    ["satty"]="Modern screenshot annotation tool"
    ["tesseract"]="OCR text extraction engine"
    ["ffmpeg"]="Gif conversion"
    ["libnotify"]="Notifications"
    ["jq"]="Json parsing"
    ["awww"]="Wallpaper switching tool"
    ["imagemagick"]="Image processing tools"
    ["dart-sass"]="scss generator"
    ["cliphist"]="Clipboard manager"
    ["qt5-wayland"]="Qt 5 Wayland support"
    ["qt6-wayland"]="Qt 6 Wayland support"
    ["qt5ct"]="Qt 5 configuration utility"
    ["qt6ct"]="Qt 6 configuration utility"
    ["xdg-user-dirs"]="User directories integration"
    ["xdg-desktop-portal-gtk"]="GTK portal backend"
    ["xdg-desktop-portal-kde"]="KDE portal backend"
    ["polkit-kde-agent"]="Polkit agent"
    ["sddm"]="Display manager"
    ["konsole"]="Dolphin terminal integration"
    ["ttf-jetbrains-mono-nerd"]="Font for kitty"
    ["ttf-material-symbols-variable"]="Material Symbols variable icon font (Google)"
    ["starship"]="Shell prompt"
    ["fish"]="Command line shell"
    ["hyprpm"]="Hyprland Plugins setup"
)

# Get essential dependencies for current OS
get_essential_deps() {
    local os="$1"
    local deps=()

    case $os in
        "arch")
            deps=(
                "awww" "rofi" "dolphin" "gwenview" "ark" "breeze" "matugen" "kitty" "nwg-displays"
                "brightnessctl" "ddcutil" "playerctl"
                "grim" "slurp" "hyprpicker" "wl-clipboard" "wf-recorder" "satty" "tesseract"
                "ffmpeg" "libnotify" "jq" "imagemagick" "dart-sass"
                "cliphist" "qt5-wayland" "qt6-wayland" "qt5ct" "qt6ct" "xdg-user-dirs"
                "xdg-desktop-portal-gtk" "xdg-desktop-portal-kde"
                "polkit-kde-agent" "sddm" "konsole" "ttf-jetbrains-mono-nerd" "ttf-material-symbols-variable" "starship" "fish" "hyprpm"
            )
            ;;
        "fedora")
            deps=(
                "awww" "rofi" "dolphin" "matugen" "kitty" "nwg-displays"
                "brightnessctl" "ddcutil" "playerctl"
                "grim" "slurp" "wl-clipboard" "wf-recorder" "satty" "tesseract"
                "ffmpeg" "libnotify" "jq" "imagemagick" "cliphist" "hyprpm"
                "awww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder" "satty" "tesseract" "ffmpeg" "notify-send" "jq" "imagemagick" "sass" "cliphist" "xdg-desktop-portal" "xdg-desktop-portal-kde" "ttf-jetbrains-mono-nerd" "starship" "fish"
            )
            ;;
        "debian")
            deps=(
               "awww" "rofi" "dolphin" "matugen" "kitty" "nwg-displays"
               "brightnessctl" "ddcutil" "playerctl"
               "grim" "slurp" "wl-clipboard" "wf-recorder" "satty" "tesseract"
               "libnotify" "ffmpeg" "jq" "imagemagick" "cliphist" "hyprpm"
               "awww" "rofi" "nautilus" "matugen" "kitty" "nwg-displays" "grim" "slurp" "wl-clipboard" "wf-recorder" "satty" "tesseract" "notify-send" "ffmpeg" "jq" "imagemagick" "sass" "cliphist" "xdg-desktop-portal" "xdg-desktop-portal-kde" "ttf-jetbrains-mono-nerd" "starship" "fish"
            )
            ;;
        *)
            log_warn "Essential dependencies not defined for $os"
            ;;
    esac

    echo "${deps[@]}"
}
