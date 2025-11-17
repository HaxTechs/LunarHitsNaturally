# 🎨 LunarHitsNaturally

> A complete Material Design desktop environment for Hyprland, built with AGS/Astal

<div align="center">

![Status](https://img.shields.io/badge/status-in%20development-orange)
![License](https://img.shields.io/badge/license-GPL--3.0-blue)
![Hyprland](https://img.shields.io/badge/hyprland-compatible-blueviolet)

**[Features](#-features)** • **[Installation](#-installation)** • **[Configuration](#️-configuration)**

</div>

---

## ✨ Philosophy

LunarHitsNaturally brings Google's Material Design to Hyprland. Unlike traditional dotfile collections, this is a cohesive desktop environment with:

- **Material You theming** - Dynamic colors from wallpapers
- **Unified components** - Built with AGS for consistency  
- **Smooth animations** - Material motion throughout
- **Practical design** - Beautiful but functional

Inspired by [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) but designed for easier maintenance.

## ✅ Features

### Currently Implemented
- [x] Base project structure
- [x] Hyprland configuration
- [x] Installation framework
- [x] Theme system foundation

### Planned
- [ ] Material-themed status bar
- [ ] Quick settings panel
- [ ] Notification center
- [ ] Application launcher
- [ ] Workspace overview
- [ ] Lock screen

## 📦 Installation

### Prerequisites

**Arch Linux:**
```bash
sudo pacman -S hyprland hyprpaper hypridle hyprlock \
               grim slurp wl-clipboard playerctl pamixer brightnessctl

# AGS
yay -S ags-git

# Matugen
yay -S matugen-bin
```

### Quick Install

```bash
git clone $REPO_URL
cd lunarhitsnaturally
chmod +x scripts/install.sh
./scripts/install.sh
```

## ⚙️ Configuration

See [docs/CONFIGURATION.md](docs/CONFIGURATION.md) for detailed configuration options.

**Change theme:**
```bash
./scripts/theme-switcher.sh /path/to/wallpaper.png
```

**Keybindings:** See [docs/KEYBINDS.md](docs/KEYBINDS.md)

## 🙏 Credits

- **[end-4](https://github.com/end-4)** - Inspiration from dots-hyprland
- **[Aylur](https://github.com/Aylur)** - AGS/Astal framework
- **[Hyprland](https://hyprland.org)** - The compositor
- **Google** - Material Design

## 📝 License

GPL-3.0 License - see [LICENSE](LICENSE)

---

<div align="center">
Made with ❤️ and lots of ☕
</div>
