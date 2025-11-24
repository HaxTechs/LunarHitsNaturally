#!/bin/bash

# Get a list of all window addresses
windows=$(hyprctl clients -j | jq -r '.[].address')

for window in $windows; do
    # Toggle floating for each window
    hyprctl dispatch togglefloating "address:$window"
done


#TODO: Toggle all float for specific Workspace