# LunarHitsNaturally - Complete Material Design Desktop Environment

## 🎨 Project Overview

LunarHitsNaturally is a complete Material Design desktop environment for Hyprland, built with AGS/Astal. Unlike traditional dotfile collections, this is a cohesive desktop environment with:

- **Material You theming** - Dynamic colors from wallpapers
- **Unified components** - Built with AGS for consistency
- **Smooth animations** - Material motion throughout
- **Practical design** - Beautiful but functional

### Current Status
- **Version**: In Development
- **License**: GPL-3.0
- **Architecture**: Modular Bash + AGS/Astal
- **Target**: Arch Linux (with multi-distro support)

### Key Features (Implemented)
- ✅ Base Hyprland configuration
- ✅ Modular installation framework
- ✅ Theme system foundation
- ✅ Dependency management
- ✅ Backup/restore system
- ✅ Validation and health checks

### Key Features (Planned)
- 🔄 Material-themed status bar with audio visualizer
- 🔄 Quick settings panel (macOS-style control center)
- 🔄 Notification center
- 🔄 Application launcher (Rofi-based)
- 🔄 Workspace overview
- 🔄 Lock screen
- 🔄 Wallpaper manager with effects

---

## 📁 Directory Structure

```
LunarHitsNaturally/
├── README.md                    # Project overview and quick start
├── LICENSE                      # GPL-3.0 license
├── .gitignore                   # Git ignore rules
├── Todo.md                      # Development roadmap and features
├── install.sh                   # Main installation script
├── docs/
│   └── PROJECT_DOCUMENTATION.md # This comprehensive documentation
├── dots/
│   └── .config/                 # Configuration files
│       ├── hypr/                # Hyprland window manager configs
│       │   ├── hyprland.conf    # Main Hyprland configuration
│       │   ├── hypridle.conf    # Idle daemon configuration
│       │   └── hyprland/
│       │       ├── keybinds.conf # Keyboard shortcuts
│       │       ├── rules.conf   # Window rules
│       │       └── ...
│       ├── ags/                 # AGS/Astal widget configurations
│       └── rofi/                # Rofi launcher configurations
└── scripts/
    ├── screenshot.sh            # Screenshot utility
    ├── theme-switcher.sh        # Wallpaper-based theme switching
    ├── dependencies/            # Dependency management
    │   ├── core.sh             # Core Hyprland dependencies
    │   ├── essential.sh        # Essential user packages
    │   ├── optional.sh         # Optional packages
    │   ├── optional-dependencies.txt # User-customizable packages
    │   ├── aur.sh              # AUR helper management
    │   ├── build.sh            # Source build utilities
    │   └── install.sh          # Cross-platform installation
    ├── modules/                 # Modular installation system
    │   ├── colors.sh           # Color utilities and theming
    │   ├── logging.sh          # Structured logging system
    │   ├── system.sh           # OS detection and utilities
    │   ├── dependencies.sh     # Dependency orchestration
    │   ├── backup.sh           # Configuration backup/restore
    │   └── validation.sh       # Installation validation
    └── utils/                   # Utility scripts
        ├── backup.sh           # Simple backup utility
        └── check-deps.sh       # Dependency verification
```

---

## 🚀 Installation

### Prerequisites

**Arch Linux:**
```bash
sudo pacman -S hyprland hyprpaper hypridle hyprlock \
             grim slurp wl-clipboard playerctl pamixer brightnessctl

# AGS (Astal)
yay -S ags-git

# Matugen (Theme generation)
yay -S matugen-bin
```

### Quick Install

```bash
git clone $REPO_URL
cd lunarhitsnaturally
chmod +x install.sh
./install.sh
```

### Advanced Installation Options

```bash
# Skip dependency installation
./install.sh --skip-deps

# Force installation despite warnings
./install.sh --force

# Show help
./install.sh --help
```

### Post-Installation

1. Log out and select Hyprland from your display manager
2. Or run: `Hyprland`
3. Press `Super+D` to open the launcher

---

## ⚙️ Configuration

### Wallpaper Management (SWWW)

LunarHitsNaturally uses SWWW for smooth wallpaper transitions and automatic theme generation.

#### Setup
- SWWW daemon starts automatically on login
- Wallpapers are stored in `~/.config/hypr/hyprland/Wallpapers/`
- Matugen automatically detects wallpaper changes and updates themes

#### Adding Wallpapers
1. Place image files in `~/Pictures/Wallpapers/` (recommended)
2. Or use `~/.config/hypr/hyprland/Wallpapers/` (symlinked)
3. Supported formats: JPG, PNG, and other common image formats
4. Name `default.jpg` for fallback wallpaper

#### Manual Wallpaper Control
```bash
# Set specific wallpaper
./scripts/theme-switcher.sh ~/Pictures/my-wallpaper.png

# Random wallpaper from collection
./scripts/theme-switcher.sh --random

# Reapply current wallpaper theme
./scripts/theme-switcher.sh --current
```

### Keybindings

See `dots/.config/hypr/hyprland/keybinds.conf` for current keybindings.

### Custom Dependencies

Edit `scripts/dependencies/optional-dependencies.txt` to add custom packages:

```bash
# Uncomment packages you want
mpv
discord
spotify
visual-studio-code-bin
```

---

## 🏗️ Architecture

### Modular Installation System

The installation system is built with focused modules:

- **colors.sh**: UI elements, banners, progress bars
- **logging.sh**: Structured logging with levels (INFO, SUCCESS, WARN, ERROR)
- **system.sh**: OS detection, package management, compatibility checks
- **dependencies.sh**: Cross-platform dependency installation orchestration
- **backup.sh**: Configuration backup/restore with manifests
- **validation.sh**: Installation verification and health scoring

### Dependency Management

**Categories:**
- **Required**: Core Hyprland packages (hyprland, hyprpaper, etc.)
- **Essential**: User-facing packages (rofi, kitty, etc.)
- **Optional**: Additional packages (ags, matugen, etc.)
- **Custom**: User-specified packages from optional-dependencies.txt

**Platform Support:**
- Arch Linux (primary, with AUR support)
- Fedora
- Debian/Ubuntu

### Backup System

- Automatic backup creation with timestamps
- Manifest files for backup contents
- Restore functionality with conflict detection
- Automatic cleanup (keeps last 5 backups)

---

## 🎯 Development Roadmap

### AGS Components

#### Status Bar
- Audio visualizer (water wavy form like Matshell)
- Multiple bar styles (at least 3)
- Configurable position
- Music card when playing
- Media controls (middle-click edges)
- Active app display with fade effect
- CPU/RAM usage section
- Blur effects with Matugen colors
- Scroll controls (volume/brightness)
- Workspace indicators (1-10)
- Right-click workspace for launcher

#### Notifications
- Configurable position
- Multiple notification styles (at least 2)
- Wallpaper/theme change notifications
- Slick rectangle design with smooth corners
- Close button (X) with timer indicator
- Timer position options (around X or main rectangle)

#### Control Center
- macOS-style arrangement
- Main and Sounds sections (side-by-side)
- Media player integration with wavy effects
- Bluetooth, WiFi, Airplane mode controls
- Power options (shutdown, restart, etc.)
- Battery saver, Caffeine (screen on), Night light
- Calendar popup integration
- Simple todo section (add/delete)

#### Popups
- Yes/No confirmation dialogs
- Clipboard copy toasts
- System notifications

### Rofi Integration
- Application launcher
- Search functionality
- Emoji viewer
- Keybind viewer
- Wallpaper popup with images
- Multiple styles using Matugen colors

### Additional Components
- **SWWW**: Wallpaper management with smooth transition effects
- **SDDM**: Login manager (potentially for lockscreen)
- **Screenshot/Screen Record**: Grim + Slurp, Swappy editing, Wf-recorder

### Technical Notes
- Build on latest AGS version and lock it to prevent breakages
- All components should integrate with Matugen color generation
- Focus on Material Design principles throughout

---

## 🔧 Development Guidelines

### Code Style
- Bash: Use functions, avoid global variables
- Documentation: Comprehensive comments and READMEs
- Error handling: Graceful failures with helpful messages
- Logging: Use structured logging throughout

### Testing
- Run validation checks: `./scripts/utils/check-deps.sh`
- Test installation on clean system
- Verify backup/restore functionality
- Check cross-platform compatibility

### Contributing
1. Fork the repository
2. Create a feature branch
3. Make changes with proper documentation
4. Test thoroughly
5. Submit pull request

---

## 🐛 Troubleshooting

### Common Issues

#### Installation Fails
- Check internet connection
- Verify sudo access
- Ensure base-devel is installed (Arch)
- Check available disk space (>100MB)

#### Dependencies Not Found
- Update package databases: `sudo pacman -Sy`
- Check AUR helper installation
- Verify package names in optional-dependencies.txt

#### Theme Not Applying
- Ensure Matugen is installed
- Check wallpaper file permissions
- Verify Hyprland is running

#### Permission Issues
- Run installation as regular user (not root)
- Check file ownership in ~/.config
- Re-run with sudo for system packages only

### Debug Information
- Check installation log: `/tmp/lunarhitsnaturally-install.log`
- Run health check: `./scripts/modules/validation.sh`
- Verify dependencies: `./scripts/utils/check-deps.sh`

### Getting Help
- Check existing issues on GitHub
- Review documentation in docs/
- Test with minimal configuration first

---

## 📋 File Reference

### Configuration Files
- `hyprland.conf`: Main window manager configuration
- `keybinds.conf`: Keyboard shortcuts and bindings
- `rules.conf`: Application-specific window rules
- `hypridle.conf`: Idle daemon settings

### Scripts
- `install.sh`: Main installation orchestrator
- `theme-switcher.sh`: Dynamic theming from wallpapers
- `screenshot.sh`: Screenshot utilities

### Dependencies
- `core.sh`: Critical Hyprland packages
- `essential.sh`: User-facing applications
- `optional.sh`: Additional packages
- `aur.sh`: AUR helper management

---

## 🎉 Credits

- **end-4**: Inspiration from dots-hyprland
- **Aylur**: AGS/Astal framework
- **Hyprland Team**: The compositor
- **Google**: Material Design principles
- **Matugen**: Dynamic theming

---

*Made with ❤️ and lots of ☕ - Building the future of Linux desktop environments*