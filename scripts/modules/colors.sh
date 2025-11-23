#!/bin/bash
# Color utilities module

# Print ASCII banner
print_banner() {
    cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════════════════╗
║                                                                                  ║
║    ██╗    ██╗   ██╗███╗   ██╗ █████╗ ██████╗    ██╗  ██╗██╗████████╗███████╗     ║
║    ██║    ██║   ██║████╗  ██║██╔══██╗██╔══██╗   ██║  ██║██║╚══██╔══╝██╔════╝     ║
║    ██║    ██║   ██║██╔██╗ ██║███████║██████╔╝   ███████║██║   ██║   ███████╗     ║
║    ██║    ██║   ██║██║╚██╗██║██╔══██║██╔══██╗   ██╔══██║██║   ██║   ╚════██║     ║
║    ██████╗╚██████╔╝██║ ╚████║██║  ██║██║  ██║   ██║  ██║██║   ██║   ███████║     ║
║    ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝  ╚═╝╚═╝   ╚═╝   ╚══════╝     ║
║                                                                                  ║
║    ███╗   ██╗ █████╗ ████████╗██╗   ██╗██████╗  █████╗ ██╗     ██╗     ██╗   ██╗ ║
║    ████╗  ██║██╔══██╗╚══██╔══╝██║   ██║██╔══██╗██╔══██╗██║     ██║     ╚██╗ ██╔╝ ║
║    ██╔██╗ ██║███████║   ██║   ██║   ██║██████╔╝███████║██║     ██║      ╚████╔╝  ║
║    ██║╚██╗██║██╔══██║   ██║   ██║   ██║██╔══██╗██╔══██║██║     ██║       ╚██╔╝   ║
║    ██║ ╚████║██║  ██║   ██║   ╚██████╔╝██║  ██║██║  ██║███████╗███████╗   ██║    ║
║    ╚═╝  ╚═══╝╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝   ╚═╝    ║
║                                                                                  ║
╚══════════════════════════════════════════════════════════════════════════════════╝
EOF
}

# Color variables for consistent theming
get_theme_colors() {
    case "${THEME:-default}" in
        "diablo")
            echo -e "\033[0;31m" # Red
            echo -e "\033[0;32m" # Green  
            echo -e "\033[1;33m" # Yellow
            echo -e "\033[0;34m" # Blue
            ;;
        "material")
            echo -e "\033[0;33m" # Amber
            echo -e "\033[0;34m" # Blue
            echo -e "\033[0;36m" # Cyan
            echo -e "\033[0;35m" # Purple
            ;;
        *)
            # Default colors
            echo -e "\033[0;31m" # Red
            echo -e "\033[0;32m" # Green
            echo -e "\033[1;33m" # Yellow
            echo -e "\033[0;34m" # Blue
            ;;
    esac
}

# Validate color support
check_color_support() {
    if [[ -t 1 ]]; then
        if [[ -n "$COLORTERM" ]] || [[ "$TERM" == *256color* ]]; then
            return 0
        fi
    fi
    return 1
}

# Enhanced progress bar
show_progress() {
    local current=$1
    local total=$2
    local task="$3"
    local percent=$((current * 100 / total))
    local filled=$((percent / 2))
    local empty=$((50 - filled))
    
    printf "\r${BLUE}[INFO]${NC} ${task} ["
    printf "%${filled}s" | tr ' ' '█'
    printf "%${empty}s" | tr ' ' '░'
    printf "] ${percent}%%"
    
    if [[ $current -eq $total ]]; then
        echo ""
    fi
}