# LunarHitsNaturally Enhanced Dependency Management

## Overview

The LunarHitsNaturally installation system now includes advanced dependency management features including optional dependency files, automatic AUR helper setup, and intelligent package installation.

## New Features

### 1. Optional Dependencies File
**File:** `scripts/optional-dependencies.txt`

Users can now customize their installation by adding package names to this file. The script will automatically install these packages using available package managers.

#### Usage:
1. Edit `scripts/optional-dependencies.txt`
2. Uncomment or add package names (one per line)
3. Run the installation script
4. Packages will be installed from pacman or AUR automatically

#### Example:
```bash
# Uncomment packages you want installed
mpv
discord
spotify
visual-studio-code-bin
btop
fastfetch
```

### 2. AUR Helper Support
The system now supports AUR (Arch User Repository) helpers for installing packages not available in official repositories.

#### Supported AUR Helpers:
- **yay** - Most popular AUR helper
- **paru** - Modern AUR helper

#### Automatic Setup:
If no AUR helper is found, the system will:
1. Check if you're on Arch Linux
2. Install required build tools (git, base-devel)
3. Clone yay from the official AUR repository
4. Build and install yay using makepkg

### 3. Enhanced Installation Flow

#### For Arch Linux:
1. **Required Dependencies**: Core Hyprland packages
2. **Optional Dependencies**: Recommended packages for full functionality  
3. **Custom Dependencies**: User-specified packages from the file

#### Installation Priority:
1. Try pacman first (official repositories)
2. If not found and AUR helper available, try AUR
3. Provide clear feedback on installation success/failure

### 4. Smart Dependency Detection

The system now categorizes dependencies:

#### Required Dependencies (Critical):
- `hyprland` - Window Manager
- `hyprpaper` - Wallpaper Manager
- `hypridle` - Idle Daemon
- `hyprlock` - Screen Lock

#### Optional Dependencies (Recommended):
- `ags` - Widget System
- `matugen` - Theme Generator
- `grim` - Screenshot Tool
- `slurp` - Region Selection
- `wl-clipboard` - Clipboard Manager
- `playerctl` - Media Controller
- `pamixer` - Audio Mixer
- `brightnessctl` - Brightness Control
- `fuzzel` - Application Launcher
- `rofi` - Alternative Launcher

#### Custom Dependencies (User-defined):
- Read from `optional-dependencies.txt`
- Installed with AUR support when available

## Installation Examples

### Standard Installation:
```bash
./scripts/install_modular.sh
```

### Skip Dependencies:
```bash
./scripts/install_modular.sh --skip-deps
```

### Force Installation:
```bash
./scripts/install_modular.sh --force
```

### With Custom Dependencies:
1. Edit `scripts/optional-dependencies.txt`
2. Add your packages:
   ```
   spotify
   discord
   visual-studio-code-bin
   ```
3. Run installation:
   ```bash
   ./scripts/install_modular.sh
   ```

## AUR Helper Setup Process

### Automatic Setup:
When no AUR helper is found, the script will:

1. **Detection**: Check for existing yay/paru installation
2. **Confirmation**: Ask user if they want to setup yay
3. **Prerequisites**: Install git and base-devel if missing
4. **Installation**: Clone and build yay from AUR
5. **Validation**: Verify yay installation success

### Manual AUR Helper Installation:
If you prefer to install AUR helpers manually:

#### Install yay:
```bash
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
```

#### Install paru:
```bash
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
```

## Error Handling

### Graceful Failures:
- If AUR helper setup fails, continues with pacman only
- Provides helpful error messages and next steps
- Logs all installation attempts for debugging

### User Feedback:
- Clear success/failure messages for each package
- Summary of installation results
- Suggestions for manual installation if needed

## Troubleshooting

### Common Issues:

#### AUR Helper Not Working:
1. Check if build tools are installed: `git base-devel`
2. Verify internet connection
3. Check AUR repository status

#### Package Not Found:
1. Verify package name spelling
2. Check if available in repos: `pacman -Ss package-name`
3. For AUR: `yay -Ss package-name`

#### Permission Issues:
1. Ensure sudo access for package installation
2. Check user is in sudoers file
3. Verify file permissions

### Debug Information:
The enhanced logging system provides detailed information about:
- AUR helper detection and setup
- Package installation attempts and results
- Fallback mechanisms and error conditions

## Benefits

### For Users:
- **Customization**: Install only packages you need
- **Convenience**: Automatic AUR support
- **Reliability**: Smart fallback mechanisms
- **Transparency**: Clear installation feedback

### For Developers:
- **Maintainability**: Modular dependency management
- **Extensibility**: Easy to add new features
- **Debugging**: Comprehensive logging
- **Compatibility**: Cross-distribution support

## Future Enhancements

### Planned Features:
1. **Interactive Mode**: GUI for package selection
2. **Package Groups**: Predefined package collections
3. **Dependency Trees**: Visual dependency relationships
4. **Update System**: Keep packages updated
5. **Rollback**: Undo package installations

### Potential Additions:
- Snap/Flatpak support
- Docker container integration
- Configuration profiling
- Package version pinning