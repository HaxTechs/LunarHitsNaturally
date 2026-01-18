import { Gdk } from "ags/gtk4";
import Gio from "gi://Gio";

/**
 * Wallpaper item interface
 */
export interface WallpaperItem {
  id: string;
  name: string;
  description?: string;
  path: string;
  file: Gio.File;
  previewColors?: string[];
}

/**
 * Theme mode options
 */
export const THEME_MODE_OPTIONS = [
  { value: "auto", label: "Auto" },
  { value: "light", label: "Light" },
  { value: "dark", label: "Dark" },
] as const;

/**
 * Theme scheme options (Material You schemes)
 */
export const THEME_SCHEME_OPTIONS = [
  { value: "auto", label: "Auto" },
  { value: "scheme-tonal-spot", label: "Tonal Spot" },
  { value: "scheme-vibrant", label: "Vibrant" },
  { value: "scheme-neutral", label: "Neutral" },
  { value: "scheme-expressive", label: "Expressive" },
  { value: "scheme-monochrome", label: "Monochrome" },
  { value: "scheme-fidelity", label: "Fidelity" },
  { value: "scheme-content", label: "Content" },
  { value: "scheme-rainbow", label: "Rainbow" },
  { value: "scheme-fruit-salad", label: "Fruit Salad" },
] as const;

export type ThemeMode = (typeof THEME_MODE_OPTIONS)[number]["value"];
export type ThemeScheme = (typeof THEME_SCHEME_OPTIONS)[number]["value"];

/**
 * Theme properties for analysis and application
 */
export interface ThemeProperties {
  tone: number;
  chroma: number;
  mode: ThemeMode;
  scheme: ThemeScheme;
}

/**
 * Cached thumbnail
 */
export interface CachedThumbnail {
  texture: Gdk.Texture;
  timestamp: number;
  lastAccessed: number;
}

/**
 * Wallpaper set result
 */
export interface WallpaperSetResult {
  success: boolean;
  error?: Error;
}