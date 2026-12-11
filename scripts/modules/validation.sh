#!/bin/bash
# Configuration validation module

# Validate installation
validate_installation() {
    log_info "Validating installation..."
    
    local validation_passed=true
    
    # Validate configuration files
    if ! validate_config_files; then
        validation_passed=false
    fi
    
    # Validate file permissions
    if ! validate_file_permissions; then
        validation_passed=false
    fi
    
    # Validate dependencies
    if ! validate_runtime_dependencies; then
        validation_passed=false
    fi
    
    # Validate themes
    if ! validate_theme_files; then
        log_warn "Theme validation failed (non-critical)"
    fi
    
    if $validation_passed; then
        success "Installation validation passed"
    else
        log_error "Installation validation failed"
        return 1
    fi
}

# Validate configuration files
validate_config_files() {
    log_info "Validating configuration files..."
    
    local required_files=(
        "$HOME/.config/hypr/hyprland.lua"
        "$HOME/.config/hypr/hyprland/keybinds.lua"
        "$HOME/.config/hypr/hyprland/rules.lua"
        "$HOME/.config/hypr/decoration.lua"
        "$HOME/.config/hypr/colors.lua"
        "$HOME/.config/hypr/monitors.lua"
        "$HOME/.config/lunar/config.json"
        "$HOME/.config/quickshell/lunar/shell.qml"
    )
    
    local missing_files=()
    
    for file in "${required_files[@]}"; do
        if [[ ! -f "$file" ]]; then
            missing_files+=("$file")
        else
            # Check if file is readable
            if [[ ! -r "$file" ]]; then
                missing_files+=("$file (unreadable)")
            fi
        fi
    done
    
    if [[ ${#missing_files[@]} -gt 0 ]]; then
        log_error "Missing or unreadable configuration files:"
        for file in "${missing_files[@]}"; do
            log_error "  - $file"
        done
        return 1
    fi
    
    # Validate Hyprland configuration syntax
    if command_exists Hyprland; then
        local verify_out=""
        verify_out="$(Hyprland --verify-config 2>&1 || true)"
        if grep -Fq "config ok" <<<"$verify_out"; then
            log_info "Hyprland Lua configuration verified cleanly"
        else
            log_error "Hyprland configuration verification failed:"
            echo "$verify_out" | tail -n 20 | while IFS= read -r line; do
                log_error "  $line"
            done
            return 1
        fi
    elif command_exists hyprctl; then
        if ! hyprctl version >/dev/null 2>&1; then
            log_warn "Hyprland validation skipped (not running)"
        fi
    fi
    
    success "Configuration files validation passed"
    return 0
}

# Validate file permissions
validate_file_permissions() {
    log_info "Validating file permissions..."
    
    local permission_issues=()
    
    # Check script permissions
    for script in "$HOME/.config/hypr/hyprland/scripts"/*.sh; do
        if [[ -f "$script" ]]; then
            if [[ ! -x "$script" ]]; then
                permission_issues+=("$script (not executable)")
            fi
        fi
    done
    
    # Check config directories
    local config_dirs=(
        "$HOME/.config/hypr"
        "$HOME/.config/hypr/hyprland"
        "$HOME/.config/hypr/custom"
        "$HOME/.config/rofi"
    )
    
    for dir in "${config_dirs[@]}"; do
        if [[ -d "$dir" ]]; then
            if [[ ! -w "$dir" ]]; then
                permission_issues+=("$dir (not writable)")
            fi
        fi
    done
    
    if [[ ${#permission_issues[@]} -gt 0 ]]; then
        log_warn "Permission issues found:"
        for issue in "${permission_issues[@]}"; do
            log_warn "  - $issue"
        done
        
        # Attempt to fix permissions
        log_info "Attempting to fix permissions..."
        
        for script in "$HOME/.config/hypr/hyprland/scripts"/*.sh; do
            if [[ -f "$script" ]]; then
                chmod +x "$script" 2>/dev/null || true
            fi
        done
        
        log_info "Permissions fixed"
    fi
    
    success "File permissions validation completed"
    return 0
}

# Validate runtime dependencies
validate_runtime_dependencies() {
    log_info "Validating runtime dependencies..."
    
    local missing_runtime=()
    
    # Check for critical runtime commands and services
    local runtime_deps=("Hyprland" "matugen" "cliphist")
    
    for dep in "${runtime_deps[@]}"; do
        if ! command -v "$dep" >/dev/null 2>&1; then
            missing_runtime+=("$dep")
        fi
    done
    
    # Check for graphics drivers
    if ! lspci | grep -i vga | grep -qi intel && \
       ! lspci | grep -i vga | grep -qi amd && \
       ! lspci | grep -i vga | grep -qi nvidia; then
        log_warn "No recognized graphics card found"
    fi
    
    if [[ ${#missing_runtime[@]} -gt 0 ]]; then
        log_warn "Missing runtime libraries: ${missing_runtime[*]}"
        log_info "This may cause issues at runtime"
    fi

    if ! command -v qs >/dev/null 2>&1 && ! command -v quickshell >/dev/null 2>&1; then
        log_warn "Missing runtime shell: quickshell/qs"
        log_info "Quickshell is required for the qs-v2 branch"
    fi
    
    success "Runtime dependencies validation completed"
    return 0
}

# Validate theme files
validate_theme_files() {
    log_info "Validating theme files..."
    
    local theme_issues=()
    local required_theme_files=(
        "$HOME/.config/matugen/config.toml"
        "$HOME/.config/matugen/templates/ui/gtk/gtk4.css"
        "$HOME/.config/matugen/templates/ui/kde/kde-plasma.colors"
    )

    for theme_file in "${required_theme_files[@]}"; do
        if [[ ! -f "$theme_file" ]]; then
            theme_issues+=("missing $(basename "$theme_file")")
        fi
    done

    if [[ ${#theme_issues[@]} -gt 0 ]]; then
        log_warn "Theme issues found:"
        for issue in "${theme_issues[@]}"; do
            log_warn "  - $issue"
        done
        return 1
    fi
    
    success "Theme files validation passed"
    return 0
}

# Validate system compatibility
validate_system_compatibility() {
    log_info "Validating system compatibility..."
    
    local issues=()
    
    # Check Wayland support
    if [[ -z "$WAYLAND_DISPLAY" ]]; then
        if [[ -n "$DISPLAY" ]]; then
            issues+=("X11 detected, Hyprland requires Wayland")
        else
            log_warn "No display server detected"
        fi
    fi
    
    # Check for required kernel features
    if ! modinfo drm >/dev/null 2>&1; then
        issues+=("DRM kernel module not available")
    fi
    
    # Check available memory
    local available_mem=$(free -m | awk 'NR==2{print $7}')
    if [[ $available_mem -lt 1000 ]]; then
        issues+=("Low available memory: ${available_mem}MB")
    fi
    
    # Check for necessary permissions
    if [[ $EUID -eq 0 ]]; then
        log_warn "Running as root is not recommended"
    fi
    
    if [[ ${#issues[@]} -gt 0 ]]; then
        log_warn "System compatibility issues:"
        for issue in "${issues[@]}"; do
            log_warn "  - $issue"
        done
        
        if [[ "$FORCE_INSTALL" != "true" ]]; then
            echo ""
            read -p "Continue despite compatibility issues? (y/N): " -n 1 -r
            echo
            [[ ! $REPLY =~ ^[Yy]$ ]] && return 1
        fi
    fi
    
    success "System compatibility validation completed"
    return 0
}

# Run comprehensive health check
run_health_check() {
    log_info "Running comprehensive health check..."
    
    local health_score=0
    local max_score=10
    
    # Check 1: Configuration files
    if validate_config_files >/dev/null 2>&1; then
        health_score=$((health_score + 2))
        log_success "✓ Configuration files healthy"
    else
        log_error "✗ Configuration files have issues"
    fi
    
    # Check 2: File permissions
    if validate_file_permissions >/dev/null 2>&1; then
        health_score=$((health_score + 2))
        log_success "✓ File permissions healthy"
    else
        log_error "✗ File permissions have issues"
    fi
    
    # Check 3: Dependencies
    if check_dependencies >/dev/null 2>&1; then
        health_score=$((health_score + 3))
        log_success "✓ Dependencies healthy"
    else
        log_warn "⚠ Some dependencies missing"
        health_score=$((health_score + 1))
    fi
    
    # Check 4: Themes
    if validate_theme_files >/dev/null 2>&1; then
        health_score=$((health_score + 1))
        log_success "✓ Theme system healthy"
    else
        log_warn "⚠ Theme system has issues"
    fi
    
    # Check 5: System compatibility
    if validate_system_compatibility >/dev/null 2>&1; then
        health_score=$((health_score + 2))
        log_success "✓ System compatibility good"
    else
        log_warn "⚠ System compatibility issues"
    fi
    
    # Report health score
    echo ""
    log_info "Health Check Results:"
    echo "====================="
    echo "Score: $health_score/$max_score"
    
    if [[ $health_score -ge 8 ]]; then
        echo "Status: Excellent ✓"
        log_success "System health is excellent!"
    elif [[ $health_score -ge 6 ]]; then
        echo "Status: Good ✓"
        log_success "System health is good"
    elif [[ $health_score -ge 4 ]]; then
        echo "Status: Fair ⚠"
        log_warn "System health is fair, some issues detected"
    else
        echo "Status: Poor ✗"
        log_error "System health is poor, significant issues detected"
    fi
    
    return $health_score
}

# Generate validation report
generate_validation_report() {
    local report_file="$HOME/.config/lunarhitsnaturally-validation-report.txt"
    
    log_info "Generating validation report..."
    
    {
        echo "LunarHitsNaturally Validation Report"
        echo "=================================="
        echo "Date: $(date)"
        echo "User: $(whoami)"
        echo "Host: $(hostname)"
        echo "OS: $(uname -a)"
        echo ""
        echo "=== Configuration Files ==="
        for conf in "$HOME/.config/hypr"/*.lua "$HOME/.config/hypr/hyprland"/*.lua; do
            if [[ -f "$conf" ]]; then
                echo "$(basename "$conf"): $([[ -r "$conf" ]] && echo "OK" || echo "ERROR")"
            fi
        done
        echo ""
        echo "=== Dependencies ==="
        echo "Required:"
        for dep in "${!REQUIRED_DEPS[@]}"; do
            echo "  $dep: $(command_exists "$dep" && echo "Installed" || echo "Missing")"
        done
        echo "Optional:"
        for dep in "${!OPTIONAL_DEPS[@]}"; do
            echo "  $dep: $(command_exists "$dep" && echo "Installed" || echo "Missing")"
        done
        echo ""
        echo "=== Theme System ==="
        if [[ -d "$HOME/.config/themes" ]]; then
            echo "Themes directory: OK"
            echo "Available themes:"
            for theme in "$HOME/.config/themes"/*.conf; do
                if [[ -f "$theme" ]]; then
                    echo "  - $(basename "$theme" .conf)"
                fi
            done
        else
            echo "Themes directory: Missing"
        fi
    } > "$report_file"
    
    log_info "Validation report saved: $report_file"
}
