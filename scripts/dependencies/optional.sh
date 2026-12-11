#!/bin/bash
# Optional dependencies management

# Optional dependencies for LunarHitsNaturally
declare -A OPTIONAL_DEPS=(
    ["grim"]="Screenshot Tool"
    ["slurp"]="Region Selection"
    ["wl-clipboard"]="Clipboard Manager"
    ["playerctl"]="Media Controller"
    ["pamixer"]="Audio Mixer"
    ["pavucontrol"]="Audio Control Panel"
    ["qpwgraph"]="PipeWire Graph Inspector"
    ["brightnessctl"]="Brightness Control"
    ["fuzzel"]="Application Launcher"
)

# Read optional dependencies from file
read_optional_deps() {
    local deps_file="$SCRIPT_DIR/scripts/dependencies/optional-dependencies.txt"
    local dependencies=()

    if [[ ! -f "$deps_file" ]]; then
        log_debug "Optional dependencies file not found: $deps_file" >&2
        return 0
    fi

    log_info "Reading optional dependencies from file..." >&2

    while IFS= read -r line; do
        # Skip empty lines and comments
        [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue

        # Clean the line (remove leading/trailing whitespace)
        local clean_line=$(echo "$line" | xargs)

        # Skip if empty after cleaning
        [[ -z "$clean_line" ]] && continue

        dependencies+=("$clean_line")
        log_debug "Added optional dependency: $clean_line" >&2
    done < "$deps_file"

    if [[ ${#dependencies[@]} -gt 0 ]]; then
        log_info "Found ${#dependencies[@]} optional dependencies in file" >&2
    else
        log_info "No optional dependencies found in file" >&2
    fi

    # Print array elements separated by newlines
    if [[ ${#dependencies[@]} -gt 0 ]]; then
        printf '%s\n' "${dependencies[@]}"
    fi
}

# Get optional dependencies for current OS
get_optional_deps() {
    local os="$1"
    local deps=()

    case $os in
        "arch")
            deps=(
                "grim" "slurp" "wl-clipboard"
                "playerctl" "pamixer" "pavucontrol" "qpwgraph"
                "brightnessctl" "fuzzel"
            )
            ;;
        "fedora")
            deps=(
                "grim" "slurp" "wl-clipboard"
                "playerctl" "pamixer" "brightnessctl"
            )
            ;;
        "debian")
            deps=(
                "grim" "slurp" "wl-clipboard"
                "playerctl" "pulseaudio-utils" "brightnessctl"
            )
            ;;
        *)
            log_warn "Optional dependencies not defined for $os"
            ;;
    esac

    echo "${deps[@]}"
}
