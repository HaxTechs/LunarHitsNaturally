import Gio from "gi://Gio";
import GLib from "gi://GLib";
import type { WallpaperItem } from "./types";

export interface ScanOptions {
  includeHidden: boolean;
  maxDepth: number;
}

/**
 * Scans filesystem for wallpaper images
 */
export class FileSystemScanner {
  private readonly IMAGE_EXTENSIONS = [".jpg", ".jpeg", ".png", ".webp", ".bmp"];

  /**
   * Scan a directory for image files
   */
  scan(directory: string, options: ScanOptions): WallpaperItem[] {
    if (!GLib.file_test(directory, GLib.FileTest.EXISTS)) {
      console.warn(`Directory does not exist: ${directory}`);
      return [];
    }

    if (!GLib.file_test(directory, GLib.FileTest.IS_DIR)) {
      return [];
    }

    const files = this.scanRecursive(directory, options.maxDepth, options.includeHidden);
    return this.filesToWallpaperItems(files);
  }

  /**
   * Recursively scan directory
   */
  private scanRecursive(dir: string, level: number, includeHidden: boolean): Gio.File[] {
    if (level < 0) return [];

    const files: Gio.File[] = [];

    try {
      const enumerator = Gio.File.new_for_path(dir).enumerate_children(
        "standard::name,standard::type",
        Gio.FileQueryInfoFlags.NONE,
        null
      );

      for (const info of enumerator) {
        const file = enumerator.get_child(info);
        const basename = file.get_basename();

        if (basename?.startsWith(".") && !includeHidden) continue;

        const type = file.query_file_type(Gio.FileQueryInfoFlags.NONE, null);

        if (type === Gio.FileType.DIRECTORY && level > 0) {
          const path = file.get_path();
          if (path) {
            files.push(...this.scanRecursive(path, level - 1, includeHidden));
          }
        } else if (this.isImageFile(file)) {
          files.push(file);
        }
      }
    } catch (error) {
      console.error(`Failed to scan directory ${dir}:`, error);
    }

    return files;
  }

  /**
   * Convert Gio.File array to WallpaperItem array
   */
  private filesToWallpaperItems(files: Gio.File[]): WallpaperItem[] {
    return files
      .map((file) => {
        const path = file.get_path();
        const name = file.get_basename();

        if (!path || !name) return null;

        return {
          id: path,
          name: name,
          description: "Image",
          path: path,
          file: file,
        } as WallpaperItem;
      })
      .filter((item): item is WallpaperItem => item !== null);
  }

  /**
   * Check if file is an image
   */
  isImageFile(file: Gio.File): boolean {
    const basename = file.get_basename();
    if (!basename) return false;

    const lowerName = basename.toLowerCase();
    return this.IMAGE_EXTENSIONS.some((ext) => lowerName.endsWith(ext));
  }
}