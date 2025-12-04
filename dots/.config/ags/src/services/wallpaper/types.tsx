import Gio from "gi://Gio";
import { Gdk } from "ags/gtk4";

/**
 * Core wallpaper item interface
 */
export interface WallpaperItem {
  id: string;
  name: string;
  description?: string;
  path: string;
  file?: Gio.File;
  previewColors?: string[];
  thumbnailPath?: string;
}

/**
 * Theme properties for matugen
 */
export interface ThemeProperties {
  tone: number;
  chroma: number;
  mode: "light" | "dark" | "auto";
  scheme: string;
}

/**
 * Wallpaper scan options
 */
export interface ScanOptions {
  includeHidden?: boolean;
  maxDepth?: number;
  supportedExtensions?: string[];
}

/**
 * Thumbnail cache entry
 */
export interface CachedThumbnail {
  texture: Gdk.Texture;
  timestamp: number;
  lastAccessed: number;
}

/**
 * Wallpaper setter result
 */
export interface WallpaperSetResult {
  success: boolean;
  error?: Error;
  method?: "swww" | "hyprpaper" | "script";
}

/**
 * Theme application result
 */
export interface ThemeApplicationResult {
  success: boolean;
  error?: Error;
  wallpaperPath: string;
  theme?: ThemeProperties;
}

/**
 * Color extraction result
 */
export interface ColorExtractionResult {
  colors: string[];
  dominant: string;
  palette: {
    vibrant?: string;
    muted?: string;
    darkVibrant?: string;
    darkMuted?: string;
    lightVibrant?: string;
    lightMuted?: string;
  };
}