#!/bin/bash
# Backup current configs

BACKUP_DIR="$HOME/.config/lunarhitsnaturally-backup-$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

for dir in quickshell hypr matugen lunar; do
    if [ -d "$HOME/.config/$dir" ]; then
        cp -r "$HOME/.config/$dir" "$BACKUP_DIR/"
        echo "Backed up $dir"
    fi
done

echo "Backup created at: $BACKUP_DIR"
