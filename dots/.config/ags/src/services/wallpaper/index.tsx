import { WallpaperStore } from "./wallStore";

// Main service
export { WallpaperStore } from "./wallStore";

// Utilities
export { ThumbnailManager } from "./ThumpMan";
export { ThemeAnalyzer } from "././theme/ThemeAnalyzer";
export { ThemeApplicator } from "././theme/ThemeApplicator";
export { WallpaperSetter } from "./wallSetter";
export { FileSystemScanner } from "./wallScanner";
export { LRUCache } from "./LRUcache";

// Types
export type {
  WallpaperItem,
  ThemeProperties,
  ThemeMode,
  ThemeScheme,
  CachedThumbnail,
  WallpaperSetResult,
} from "./types";

export { THEME_MODE_OPTIONS, THEME_SCHEME_OPTIONS } from "./types";

// Singleton instance
let wallpaperStoreInstance: WallpaperStore | null = null;

export function getWallpaperStore(wallpaperDir?: string): WallpaperStore {
  if (!wallpaperStoreInstance) {
    const { WallpaperStore } = require("./wallStore");
    wallpaperStoreInstance = new WallpaperStore(wallpaperDir);
  }
  return wallpaperStoreInstance!;
}