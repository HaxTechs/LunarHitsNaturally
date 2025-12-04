/**
 * Wallpaper Service - Centralized export
 */

import { WallpaperCoordinator } from "./WallpaperCoordinator";

export { WallpaperCoordinator } from "./WallpaperCoordinator";
export { WallpaperScanner } from "./WallpaperScanner";
export { ThemeManager } from "./ThemeManager";
export { ThumbnailCache } from "./ThumbnailCache";

export type {
  WallpaperItem,
  ThemeProperties,
  ScanOptions,
  CachedThumbnail,
  WallpaperSetResult,
  ThemeApplicationResult,
  ColorExtractionResult,
} from "./types";

// Singleton getter for convenience
let coordinatorInstance: WallpaperCoordinator | null = null;

export function getWallpaperCoordinator(): WallpaperCoordinator {
  if (!coordinatorInstance) {
    coordinatorInstance = WallpaperCoordinator.getInstance();
  }
  return coordinatorInstance;
}