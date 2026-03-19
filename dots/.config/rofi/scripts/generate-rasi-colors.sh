#!/bin/bash

# Source SCSS colors from the AGS material palette
SCSS_FILE="$HOME/.config/ags/src/style/material/colors.scss"
OUT_FILE="$HOME/.config/rofi/colors/material.rasi"

# Define mappings: SCSS variable => Rofi variable name
declare -A COLORS=(
  [background]="background"
  [surface_container]="background-alt"
  [on_surface]="foreground"
  [primary_container]="selected"
  [primary]="active"
  [on_error]="urgent"
)

# Start file
echo "* {" > "$OUT_FILE"

# Extract each color from SCSS
for scss_var in "${!COLORS[@]}"; do
  hex=$(grep "\$$scss_var:" "$SCSS_FILE" | awk '{print $2}' | tr -d ';')
  [[ -n $hex ]] && echo "    ${COLORS[$scss_var]}: $hex;" >> "$OUT_FILE"
done

# End file
echo "}" >> "$OUT_FILE"
