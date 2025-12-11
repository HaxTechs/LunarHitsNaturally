#!/bin/bash
# Shell Color Variables - Generated from Material Design 3
# Source this file to use colors in bash/zsh/fish scripts

# Primary Colors
export COLOR_PRIMARY="{{ colors.primary.default.hex }}"
export COLOR_ON_PRIMARY="{{ colors.on_primary.default.hex }}"
export COLOR_PRIMARY_CONTAINER="{{ colors.primary_container.default.hex }}"
export COLOR_ON_PRIMARY_CONTAINER="{{ colors.on_primary_container.default.hex }}"

# Secondary Colors
export COLOR_SECONDARY="{{ colors.secondary.default.hex }}"
export COLOR_ON_SECONDARY="{{ colors.on_secondary.default.hex }}"
export COLOR_SECONDARY_CONTAINER="{{ colors.secondary_container.default.hex }}"
export COLOR_ON_SECONDARY_CONTAINER="{{ colors.on_secondary_container.default.hex }}"

# Tertiary Colors
export COLOR_TERTIARY="{{ colors.tertiary.default.hex }}"
export COLOR_ON_TERTIARY="{{ colors.on_tertiary.default.hex }}"
export COLOR_TERTIARY_CONTAINER="{{ colors.tertiary_container.default.hex }}"
export COLOR_ON_TERTIARY_CONTAINER="{{ colors.on_tertiary_container.default.hex }}"

# Error Colors
export COLOR_ERROR="{{ colors.error.default.hex }}"
export COLOR_ON_ERROR="{{ colors.on_error.default.hex }}"
export COLOR_ERROR_CONTAINER="{{ colors.error_container.default.hex }}"
export COLOR_ON_ERROR_CONTAINER="{{ colors.on_error_container.default.hex }}"

# Background Colors
export COLOR_BACKGROUND="{{ colors.background.default.hex }}"
export COLOR_ON_BACKGROUND="{{ colors.on_background.default.hex }}"

# Surface Colors
export COLOR_SURFACE="{{ colors.surface.default.hex }}"
export COLOR_ON_SURFACE="{{ colors.on_surface.default.hex }}"
export COLOR_SURFACE_VARIANT="{{ colors.surface_variant.default.hex }}"
export COLOR_ON_SURFACE_VARIANT="{{ colors.on_surface_variant.default.hex }}"
export COLOR_SURFACE_BRIGHT="{{ colors.surface_bright.default.hex }}"
export COLOR_SURFACE_DIM="{{ colors.surface_dim.default.hex }}"
export COLOR_SURFACE_CONTAINER_LOWEST="{{ colors.surface_container_lowest.default.hex }}"
export COLOR_SURFACE_CONTAINER_LOW="{{ colors.surface_container_low.default.hex }}"
export COLOR_SURFACE_CONTAINER="{{ colors.surface_container.default.hex }}"
export COLOR_SURFACE_CONTAINER_HIGH="{{ colors.surface_container_high.default.hex }}"
export COLOR_SURFACE_CONTAINER_HIGHEST="{{ colors.surface_container_highest.default.hex }}"

# Outline Colors
export COLOR_OUTLINE="{{ colors.outline.default.hex }}"
export COLOR_OUTLINE_VARIANT="{{ colors.outline_variant.default.hex }}"

# Other Colors
export COLOR_INVERSE_SURFACE="{{ colors.inverse_surface.default.hex }}"
export COLOR_INVERSE_ON_SURFACE="{{ colors.inverse_on_surface.default.hex }}"
export COLOR_INVERSE_PRIMARY="{{ colors.inverse_primary.default.hex }}"
export COLOR_SHADOW="{{ colors.shadow.default.hex }}"
export COLOR_SCRIM="{{ colors.scrim.default.hex }}"

# ANSI Color Codes for terminal output
export ANSI_BLACK='\033[0;30m'
export ANSI_RED='\033[0;31m'
export ANSI_GREEN='\033[0;32m'
export ANSI_YELLOW='\033[0;33m'
export ANSI_BLUE='\033[0;34m'
export ANSI_MAGENTA='\033[0;35m'
export ANSI_CYAN='\033[0;36m'
export ANSI_WHITE='\033[0;37m'

export ANSI_BRIGHT_BLACK='\033[1;30m'
export ANSI_BRIGHT_RED='\033[1;31m'
export ANSI_BRIGHT_GREEN='\033[1;32m'
export ANSI_BRIGHT_YELLOW='\033[1;33m'
export ANSI_BRIGHT_BLUE='\033[1;34m'
export ANSI_BRIGHT_MAGENTA='\033[1;35m'
export ANSI_BRIGHT_CYAN='\033[1;36m'
export ANSI_BRIGHT_WHITE='\033[1;37m'

export ANSI_RESET='\033[0m'

# Color Aliases for easy access
alias color_primary="echo $COLOR_PRIMARY"
alias color_secondary="echo $COLOR_SECONDARY"
alias color_tertiary="echo $COLOR_TERTIARY"
alias color_error="echo $COLOR_ERROR"
alias color_primary_container="echo $COLOR_PRIMARY_CONTAINER"

# Function to print color palette
print_palette() {
    echo "Material Design 3 Color Palette"
    echo "================================"
    echo "Primary: $COLOR_PRIMARY"
    echo "Secondary: $COLOR_SECONDARY"
    echo "Tertiary: $COLOR_TERTIARY"
    echo "Error: $COLOR_ERROR"
    echo "Background: $COLOR_BACKGROUND"
    echo "Surface: $COLOR_SURFACE"
    echo "Outline: $COLOR_OUTLINE"
}

# Function to use color in echo (example)
# Usage: echo -e "$(colored_text 'Hello' $COLOR_PRIMARY)"
colored_text() {
    local text="$1"
    local color="${2:-$COLOR_PRIMARY}"
    echo -e "\033[38;2;${color:1:2};${color:3:2};${color:5:2}m${text}\033[0m"
}
