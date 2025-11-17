#!/bin/bash
# Logging utilities module

LOG_FILE="${LOG_FILE:-/tmp/lunarhitsnaturally-install.log}"

# Enhanced logging with different levels
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1" | tee -a "$LOG_FILE"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1" | tee -a "$LOG_FILE"
}

log_warn() {
    echo -e "${YELLOW}[!]${NC} $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo -e "${RED}[✗]${NC} $1" | tee -a "$LOG_FILE"
}

log_debug() {
    if [[ "${DEBUG:-false}" == "true" ]]; then
        echo -e "${BLUE}[DEBUG]${NC} $1" | tee -a "$LOG_FILE"
    fi
}

# Log file management
init_log() {
    # Create log file with header
    {
        echo "LunarHitsNaturally Installation Log"
        echo "=================================="
        echo "Date: $(date)"
        echo "User: $(whoami)"
        echo "Host: $(hostname)"
        echo "OS: $(uname -a)"
        echo ""
    } > "$LOG_FILE"
}

# Log command execution with output
log_command() {
    local cmd="$1"
    local description="$2"
    
    log_info "Executing: $description"
    log_debug "Command: $cmd"
    
    if eval "$cmd" >> "$LOG_FILE" 2>&1; then
        log_success "$description completed successfully"
        return 0
    else
        local exit_code=$?
        log_error "$description failed with exit code $exit_code"
        return $exit_code
    fi
}

# Log system information
log_system_info() {
    log_info "System Information:"
    log_info "  OS: $(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"
    log_info "  Kernel: $(uname -r)"
    log_info "  Architecture: $(uname -m)"
    log_info "  User: $(whoami)"
    log_info "  Home: $HOME"
    log_info "  Shell: $SHELL"
}

# Log installation summary
log_installation_summary() {
    log_info "Installation Summary:"
    log_info "  Log file: $LOG_FILE"
    log_info "  Install location: $HOME/.config"
    log_info "  Backup location: $HOME/.config/lunarhitsnaturally-backup"
    log_info "  Theme: ${THEME:-default}"
}