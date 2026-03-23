#!/bin/bash
# Check system dependencies

DEPS=(
    "hyprland:Hyprland compositor"
    "ags:AGS shell"
    "matugen:Color generation"
    "wpctl:PipeWire control tool"
    "pactl:PulseAudio compatibility tool"
    "bluetoothctl:Bluetooth control tool"
    "grim:Screenshots"
    "slurp:Screen selection"
    "wl-clipboard:Clipboard"
)

echo "Checking dependencies..."
MISSING=0

for dep in "${DEPS[@]}"; do
    IFS=':' read -r cmd desc <<< "$dep"
    if command -v "$cmd" &> /dev/null; then
        echo "✓ $desc"
    else
        echo "✗ $desc (missing: $cmd)"
        ((MISSING++))
    fi
done

echo ""
[ $MISSING -eq 0 ] && echo "All dependencies installed!" || echo "$MISSING dependencies missing"
