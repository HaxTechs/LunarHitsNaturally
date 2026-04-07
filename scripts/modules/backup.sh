#!/bin/bash
# Backup management module

# Backup directory
BACKUP_DIR="$HOME/.config/lunarhitsnaturally-backup"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# Backup existing configurations
backup_existing_configs() {
    log_info "Backing up existing configurations..."
    
    # Create backup directory
    local backup_path="$BACKUP_DIR/$TIMESTAMP"
    mkdir -p "$backup_path"
    
    # Config directories to backup
    local config_dirs=(
        "hypr"
        "quickshell"
        "lunar"
        "rofi"
        "matugen"
        "hyprlock"
    )
    
    local backed_up=()
    local skipped=()
    
    for dir in "${config_dirs[@]}"; do
        local source_dir="$HOME/.config/$dir"
        
        if [[ -d "$source_dir" ]]; then
            log_info "Backing up $dir..."
            
            # Create backup with proper error handling
            if cp -r "$source_dir" "$backup_path/" 2>/dev/null; then
                backed_up+=("$dir")
                log_debug "Backed up $dir to $backup_path"
            else
                log_warn "Failed to backup $dir"
                skipped+=("$dir")
            fi
        else
            log_debug "No existing $dir directory found, skipping"
        fi
    done
    
    # Backup home directory configs if they exist
    local home_configs=(
        ".wallpaper"
        ".theme_colors"
    )
    
    for config in "${home_configs[@]}"; do
        local source_file="$HOME/$config"
        if [[ -f "$source_file" ]]; then
            cp "$source_file" "$backup_path/" 2>/dev/null && log_debug "Backed up $config"
        fi
    done
    
    # Create backup manifest
    create_backup_manifest "$backup_path" "${backed_up[@]}"
    
    # Report results
    if [[ ${#backed_up[@]} -gt 0 ]]; then
        success "Backed up ${#backed_up[@]} directories: ${backed_up[*]}"
    fi
    
    if [[ ${#skipped[@]} -gt 0 ]]; then
        log_warn "Skipped ${#skipped[@]} directories: ${skipped[*]}"
    fi
    
    log_info "Backup location: $backup_path"
    
    # Keep only last 5 backups
    cleanup_old_backups
}

# Create backup manifest
create_backup_manifest() {
    local backup_path="$1"
    shift
    local backed_up=("$@")
    
    local manifest="$backup_path/manifest.txt"
    
    {
        echo "LunarHitsNaturally Backup Manifest"
        echo "=================================="
        echo "Date: $(date)"
        echo "Backup ID: $TIMESTAMP"
        echo "User: $(whoami)"
        echo "Host: $(hostname)"
        echo ""
        echo "Backed up directories:"
        for dir in "${backed_up[@]}"; do
            echo "  - $dir"
        done
        echo ""
        echo "Installation can be restored using:"
        echo "  ./scripts/restore.sh --backup $TIMESTAMP"
    } > "$manifest"
    
    log_debug "Backup manifest created: $manifest"
}

# Cleanup old backups
cleanup_old_backups() {
    log_debug "Cleaning up old backups..."
    
    if [[ ! -d "$BACKUP_DIR" ]]; then
        return 0
    fi
    
    # Count backups (excluding current)
    local backup_count=$(find "$BACKUP_DIR" -maxdepth 1 -type d -name "*_*" | wc -l)
    
    if [[ $backup_count -gt 5 ]]; then
        # Remove oldest backups
        find "$BACKUP_DIR" -maxdepth 1 -type d -name "*_*" | sort | head -n -5 | while read -r old_backup; do
            log_debug "Removing old backup: $old_backup"
            rm -rf "$old_backup"
        done
    fi
}

# Restore from backup
restore_from_backup() {
    local backup_id="$1"
    
    if [[ -z "$backup_id" ]]; then
        log_error "Backup ID required for restoration"
        return 1
    fi
    
    local backup_path="$BACKUP_DIR/$backup_id"
    
    if [[ ! -d "$backup_path" ]]; then
        log_error "Backup not found: $backup_path"
        return 1
    fi
    
    log_info "Restoring from backup: $backup_id"
    
    # Check if backup has manifest
    if [[ -f "$backup_path/manifest.txt" ]]; then
        log_info "Backup manifest found:"
        cat "$backup_path/manifest.txt" | sed 's/^/  /'
    fi
    
    # Confirm restoration
    if [[ "$FORCE_INSTALL" != "true" ]]; then
        echo ""
        read -p "Restore configurations from backup? (y/N): " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && return 1
    fi
    
    # Restore configurations
    local restored=()
    
    for dir in "$backup_path"/*; do
        if [[ -d "$dir" && "$(basename "$dir")" != "manifest.txt" ]]; then
            local dir_name=$(basename "$dir")
            local target_dir="$HOME/.config/$dir_name"
            
            log_info "Restoring $dir_name..."
            
            # Backup current state before restoring
            if [[ -d "$target_dir" ]]; then
                mv "$target_dir" "${target_dir}.old.$(date +%s)" 2>/dev/null || true
            fi
            
            if cp -r "$dir" "$HOME/.config/"; then
                restored+=("$dir_name")
                log_success "Restored $dir_name"
            else
                log_error "Failed to restore $dir_name"
            fi
        fi
    done
    
    if [[ ${#restored[@]} -gt 0 ]]; then
        success "Restored ${#restored[@]} directories: ${restored[*]}"
    else
        log_warn "No configurations were restored"
    fi
}

# List available backups
list_backups() {
    log_info "Available backups:"
    
    if [[ ! -d "$BACKUP_DIR" ]]; then
        log_info "No backups directory found"
        return 0
    fi
    
    local backup_count=0
    
    for backup_path in "$BACKUP_DIR"/*; do
        if [[ -d "$backup_path" && "$(basename "$backup_path")" =~ ^[0-9]{8}_[0-9]{6}$ ]]; then
            backup_count=$((backup_count + 1))
            
            local backup_id=$(basename "$backup_path")
            local date_str="${backup_id:0:8}"
            local time_str="${backup_id:9:6}"
            
            printf "  %s - %s:%s" "$backup_id" "${date_str:0:4}-${date_str:4:2}-${date_str:6:2}" "${time_str:0:2}:${time_str:2:2}:${time_str:4:2}"
            
            if [[ -f "$backup_path/manifest.txt" ]]; then
                echo " (has manifest)"
            else
                echo ""
            fi
        fi
    done
    
    if [[ $backup_count -eq 0 ]]; then
        log_info "No backups found"
    else
        log_info "Total: $backup_count backups"
    fi
}
