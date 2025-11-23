# Wallpapers Directory

This directory contains your wallpaper images for LunarHitsNaturally.

**Note**: This is a symlink to `~/Pictures/Wallpapers` - you can add wallpapers to either location.

## Supported Formats
- JPG/JPEG
- PNG
- Any other image format supported by SWWW

## How It Works

1. **Automatic Detection**: Place wallpapers here and they will be automatically detected
2. **Theme Generation**: Matugen will extract colors from your wallpapers
3. **Material Design**: Colors are applied using Material Design 3 principles
4. **Smooth Transitions**: SWWW provides beautiful animated wallpaper transitions

## File Naming

You can name your wallpapers anything you like:
- `mountain-landscape.png`
- `city-night.jpg`
- `abstract-blue.png`

## Special Files

- `default.jpg` - This will be used as the default wallpaper if no other wallpapers are found
- Any image file in this directory will be automatically detected

## Usage

### Automatic (Recommended)
- Just add wallpapers to this directory
- Matugen will automatically detect changes and update themes

### Manual Control
- Use the theme-switcher script: `theme-switcher.sh --random`
- Or specify a specific wallpaper: `theme-switcher.sh path/to/wallpaper.png`

## Tips

- **High Resolution**: Use high-resolution images (1920x1080 or higher) for best results
- **Colorful Images**: Images with vibrant colors work best for theme generation
- **Aspect Ratio**: Images will be scaled to fit your screen resolution
- **File Size**: Keep images under 10MB for optimal performance

## Troubleshooting

- If wallpapers aren't loading, check that SWWW daemon is running
- Ensure images are valid and not corrupted
- Check file permissions (should be readable)

## Examples

```
Wallpapers/
├── mountain-sunset.jpg
├── ocean-waves.png
├── forest-green.png
├── city-lights.jpeg
└── default.jpg
```

Happy theming! 🎨