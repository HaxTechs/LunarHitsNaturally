import Gio from "gi://Gio";
import GLib from "gi://GLib";
import { Gdk } from "ags/gtk4";
import { execAsync } from "ags/process";
import { CachedThumbnail } from "./types";

/**
 * ThumbnailCache - LRU cache for wallpaper thumbnails
 */
export class ThumbnailCache {
  private cache = new Map<string, CachedThumbnail>();
  private readonly maxCacheSize: number = 50;
  private readonly thumbnailSize: number = 256;
  private readonly cacheDir: string;

  constructor() {
    this.cacheDir = `${GLib.get_user_cache_dir()}/lunar/thumbnails`;
    this.ensureCacheDir();
  }

  /**
   * Get or generate thumbnail
   */
  async getThumbnail(imagePath: string): Promise<Gdk.Texture | null> {
    // Check memory cache first
    const cached = this.cache.get(imagePath);
    if (cached) {
      cached.lastAccessed = Date.now();
      return cached.texture;
    }

    // Check disk cache
    const thumbnailPath = this.getThumbnailPath(imagePath);
    const thumbnailFile = Gio.File.new_for_path(thumbnailPath);

    if (thumbnailFile.query_exists(null)) {
      try {
        const texture = Gdk.Texture.new_from_file(thumbnailFile);
        this.cacheInMemory(imagePath, texture);
        return texture;
      } catch (error) {
        console.warn(`Failed to load cached thumbnail for ${imagePath}:`, error);
      }
    }

    // Generate new thumbnail
    return await this.generateThumbnail(imagePath);
  }

  /**
   * Generate thumbnail using ImageMagick
   */
  private async generateThumbnail(imagePath: string): Promise<Gdk.Texture | null> {
    const thumbnailPath = this.getThumbnailPath(imagePath);

    try {
      console.log(`🖼️ Generating thumbnail: ${GLib.path_get_basename(imagePath)}`);

      // Use ImageMagick to create thumbnail
      await execAsync([
        "convert",
        imagePath,
        "-thumbnail", `${this.thumbnailSize}x${this.thumbnailSize}^`,
        "-gravity", "center",
        "-extent", `${this.thumbnailSize}x${this.thumbnailSize}`,
        "-quality", "85",
        thumbnailPath
      ]);

      // Load and cache
      const thumbnailFile = Gio.File.new_for_path(thumbnailPath);
      const texture = Gdk.Texture.new_from_file(thumbnailFile);
      
      this.cacheInMemory(imagePath, texture);

      return texture;

    } catch (error) {
      console.error(`Failed to generate thumbnail for ${imagePath}:`, error);
      return null;
    }
  }

  /**
   * Cache texture in memory
   */
  private cacheInMemory(imagePath: string, texture: Gdk.Texture): void {
    // Evict oldest if cache is full
    if (this.cache.size >= this.maxCacheSize) {
      this.evictOldest();
    }

    this.cache.set(imagePath, {
      texture,
      timestamp: Date.now(),
      lastAccessed: Date.now(),
    });
  }

  /**
   * Evict least recently accessed item
   */
  private evictOldest(): void {
    let oldestKey: string | null = null;
    let oldestTime = Infinity;

    for (const [key, value] of this.cache.entries()) {
      if (value.lastAccessed < oldestTime) {
        oldestTime = value.lastAccessed;
        oldestKey = key;
      }
    }

    if (oldestKey) {
      this.cache.delete(oldestKey);
    }
  }

  /**
   * Get thumbnail file path
   */
  private getThumbnailPath(imagePath: string): string {
    const hash = this.hashPath(imagePath);
    const basename = GLib.path_get_basename(imagePath);
    return `${this.cacheDir}/${basename}_${hash}.png`;
  }

  /**
   * Simple hash function for paths
   */
  private hashPath(path: string): string {
    let hash = 0;
    for (let i = 0; i < path.length; i++) {
      hash = ((hash << 5) - hash) + path.charCodeAt(i);
      hash = hash & hash; // Convert to 32bit integer
    }
    return Math.abs(hash).toString(16);
  }

  /**
   * Ensure cache directory exists
   */
  private ensureCacheDir(): void {
    const dir = Gio.File.new_for_path(this.cacheDir);
    if (!dir.query_exists(null)) {
      try {
        dir.make_directory_with_parents(null);
        console.log(`📁 Created thumbnail cache: ${this.cacheDir}`);
      } catch (error) {
        console.error("Failed to create thumbnail cache directory:", error);
      }
    }
  }

  /**
   * Clear memory cache
   */
  clearMemoryCache(): void {
    this.cache.clear();
    console.log("🧹 Memory cache cleared");
  }

  /**
   * Clear disk cache
   */
  async clearDiskCache(): Promise<void> {
    try {
      await execAsync(`rm -rf ${this.cacheDir}/*`);
      console.log("🧹 Disk cache cleared");
      this.ensureCacheDir();
    } catch (error) {
      console.error("Failed to clear disk cache:", error);
    }
  }

  /**
   * Get cache statistics
   */
  getStats() {
    return {
      memoryItems: this.cache.size,
      maxSize: this.maxCacheSize,
      cacheDir: this.cacheDir,
    };
  }
}