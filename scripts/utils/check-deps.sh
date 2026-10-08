#!/bin/bash
# Check system dependencies

DEPS=(
    "hyprland:Hyprland compositor"
    "matugen:Color generation"
    "wpctl:PipeWire control tool"
    "pactl:PulseAudio compatibility tool"
    "bluetoothctl:Bluetooth control tool"
    "grim:Screenshots"
    "slurp:Screen selection"
    "wl-copy:Clipboard"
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

if command -v qs &> /dev/null || command -v quickshell &> /dev/null; then
    echo "✓ Quickshell shell"
else
    echo "✗ Quickshell shell (missing: qs/quickshell)"
    ((MISSING++))
fi

if fc-list : family | grep -qi "Material Symbols"; then
    echo "✓ Material Symbols font"
else
    echo "✗ Material Symbols font (missing: ttf-material-symbols-variable)"
    ((MISSING++))
fi

echo ""
[ $MISSING -eq 0 ] && echo "All dependencies installed!" || echo "$MISSING dependencies missing"
