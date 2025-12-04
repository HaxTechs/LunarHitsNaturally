import Gio from "gi://Gio";
import GLib from "gi://GLib";
import { execAsync } from "ags/process";
import { WallpaperItem, ScanOptions } from "./types";

/**
 * WallpaperScanner - Scans directories for wallpaper images
 * Extracts preview colors using ImageMagick
 */
export class WallpaperScanner {
  private readonly DEFAULT_EXTENSIONS = [
    ".jpg", ".jpeg", ".png", ".webp", ".bmp", ".gif"
  ];

  private readonly DEFAULT_DIRECTORIES = [
    `${GLib.get_home_dir()}/.local/share/wallpapers`,
    `${GLib.get_home_dir()}/Pictures/Wallpapers`,
    `${GLib.get_home_dir()}/Pictures/wallpapers`,
    "/usr/share/backgrounds",
  ];

  /**
   * Scan wallpaper directories
   */
  async scanWallpapers(customDirs?: string[]): Promise<WallpaperItem[]> {
    const directories = customDirs || this.DEFAULT_DIRECTORIES;
    const wallpapers: WallpaperItem[] = [];
    const seenPaths = new Set<string>();

    for (const dirPath of directories) {
      try {
        const items = await this.scanDirectory(dirPath);
        
        // Deduplicate
        for (const item of items) {
          if (!seenPaths.has(item.path)) {
            seenPaths.add(item.path);
            wallpapers.push(item);
          }
        }
      } catch (error) {
        console.warn(`Failed to scan ${dirPath}:`, error);
      }
    }

    console.log(`📁 Found ${wallpapers.length} unique wallpapers`);
    return wallpapers;
  }

  /**
   * Scan a single directory
   */
  private async scanDirectory(
    dirPath: string,
    options: ScanOptions = {}
  ): Promise<WallpaperItem[]> {
    const dir = Gio.File.new_for_path(dirPath);

    if (!dir.query_exists(null)) {
      throw new Error(`Directory does not exist: ${dirPath}`);
    }

    const wallpapers: WallpaperItem[] = [];
    
    try {
      // Use find command for performance
      const result = await execAsync([
        "find",
        dirPath,
        "-maxdepth", String(options.maxDepth || 2),
        "-type", "f",
        "(",
        "-iname", "*.jpg",
        "-o", "-iname", "*.jpeg",
        "-o", "-iname", "*.png",
        "-o", "-iname", "*.webp",
        ")",
      ]);

      const files = result.trim().split("\n").filter(Boolean);

      for (const filePath of files) {
        try {
          const file = Gio.File.new_for_path(filePath);
          const basename = file.get_basename() || "Unknown";

          // Skip hidden files unless explicitly included
          if (!options.includeHidden && basename.startsWith(".")) {
            continue;
          }

          wallpapers.push({
            id: filePath,
            name: basename,
            path: filePath,
            file: file,
            description: this.getFileSize(file),
          });
        } catch (error) {
          console.warn(`Failed to process ${filePath}:`, error);
        }
      }
    } catch (error) {
      console.error(`Directory scan failed for ${dirPath}:`, error);
      throw error;
    }

    return wallpapers;
  }

  /**
   * Extract preview colors from image using ImageMagick
   */
  async extractPreviewColors(wallpaper: WallpaperItem): Promise<string[]> {
    if (wallpaper.previewColors && wallpaper.previewColors.length > 0) {
      return wallpaper.previewColors;
    }

    try {
      // Use ImageMagick to extract dominant colors
      const result = await execAsync([
        "convert",
        wallpaper.path,
        "-resize", "100x100",
        "-colors", "6",
        "-unique-colors",
        "-depth", "8",
        "txt:-"
      ]);

      const colors = this.parseImageMagickOutput(result);
      wallpaper.previewColors = colors;

      return colors;

    } catch (error) {
      console.warn(`Color extraction failed for ${wallpaper.name}:`, error);
      wallpaper.previewColors = [];
      return [];
    }
  }

  /**
   * Parse ImageMagick output to extract hex colors
   */
  private parseImageMagickOutput(output: string): string[] {
    const colors: string[] = [];
    const hexRegex = /#[0-9A-Fa-f]{6}/g;
    const matches = output.match(hexRegex);

    if (matches) {
      // Take up to 6 unique colors
      const uniqueColors = [...new Set(matches)];
      colors.push(...uniqueColors.slice(0, 6));
    }

    return colors;
  }

  /**
   * Get human-readable file size
   */
  private getFileSize(file: Gio.File): string {
    try {
      const info = file.query_info(
        "standard::size",
        Gio.FileQueryInfoFlags.NONE,
        null
      );
      const bytes = info.get_size();
      const mb = (bytes / (1024 * 1024)).toFixed(2);
      return `${mb} MB`;
    } catch (error) {
      return "Unknown size";
    }
  }

  /**
   * Check if file is an image
   */
  isImageFile(file: Gio.File): boolean {
    const basename = file.get_basename();
    if (!basename) return false;

    const lowerName = basename.toLowerCase();
    return this.DEFAULT_EXTENSIONS.some(ext => lowerName.endsWith(ext));
  }
}