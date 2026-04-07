#!/bin/bash

# Source colors from the generated Matugen palette
COLORS_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/lunar/generated/quickshell/colors.json"
OUT_FILE="$HOME/.config/rofi/colors/material.rasi"

# Define mappings: JSON key => Rofi variable name
declare -A COLORS=(
  [background]="background"
  [surface]="background-alt"
  [on_surface]="foreground"
  [secondary]="selected"
  [primary]="active"
  [error]="urgent"
)

if [[ ! -f "$COLORS_FILE" ]]; then
  COLORS_FILE="$HOME/.cache/lunar/colors.json"
fi

if [[ ! -f "$COLORS_FILE" ]]; then
  echo "Generated color palette not found: $COLORS_FILE" >&2
  exit 1
fi

mkdir -p "$(dirname "$OUT_FILE")"

# Start file
echo "* {" > "$OUT_FILE"

# Extract each color from JSON
for color_key in "${!COLORS[@]}"; do
  hex=$(jq -r --arg key "$color_key" '.[$key] // empty' "$COLORS_FILE")
  [[ -n $hex ]] && echo "    ${COLORS[$color_key]}: $hex;" >> "$OUT_FILE"
done

# End file
echo "}" >> "$OUT_FILE"
