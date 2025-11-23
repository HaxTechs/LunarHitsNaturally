#!/bin/bash
# Screenshot utility

SCREENSHOTS="$HOME/Pictures/Screenshots"
mkdir -p "$SCREENSHOTS"

case "$1" in
    area)
        grim -g "$(slurp)" - | wl-copy
        notify-send "Screenshot" "Area copied to clipboard"
        ;;
    full)
        FILENAME="$SCREENSHOTS/$(date +%Y%m%d_%H%M%S).png"
        grim "$FILENAME"
        notify-send "Screenshot" "Saved to $FILENAME"
        ;;
    *)
        echo "Usage: $0 {area|full}"
        exit 1
        ;;
esac
