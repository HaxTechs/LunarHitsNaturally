import GObject from "ags/gobject";
import GLib from "gi://GLib";
import GdkPixbuf from "gi://GdkPixbuf";
import { Gdk } from "ags/gtk4";
import { register, signal } from "ags/gobject";
import type { CachedThumbnail } from "./types";

interface ThumbnailRequest {
  path: string;
  resolve: (texture: Gdk.Texture | null) => void;
  reject: (error: any) => void;
}

/**
 * Manages thumbnail generation and caching
 * Uses GdkPixbuf for fast, non-blocking thumbnail generation
 */
@register({ GTypeName: "ThumbnailManager" })
export class ThumbnailManager extends GObject.Object {
  private cache = new Map<string, CachedThumbnail>();
  private queue: ThumbnailRequest[] = [];
  private processing = false;
  private readonly maxCacheSize: number = 100;
  private readonly thumbnailWidth: number = 280;
  private readonly thumbnailHeight: number = 200;

  @signal([String], GObject.TYPE_NONE, { default: false })
  thumbnailReady(path: string): undefined {}

  constructor(maxCacheSize?: number) {
    super();
    if (maxCacheSize) {
      this.maxCacheSize = maxCacheSize;
    }
  }

  /**
   * Get thumbnail for image path (async)
   */
  async getThumbnail(imagePath: string): Promise<Gdk.Texture | null> {
    // Check cache first
    const cached = this.cache.get(imagePath);
    if (cached) {
      cached.lastAccessed = Date.now();
      return cached.texture;
    }

    // Add to queue and return promise
    return new Promise((resolve, reject) => {
      this.queue.push({ path: imagePath, resolve, reject });
      this.processQueue();
    });
  }

  /**
   * Check if thumbnail is cached
   */
  hasThumbnail(imagePath: string): boolean {
    return this.cache.has(imagePath);
  }

  /**
   * Get cached thumbnail (sync)
   */
  getCached(imagePath: string): Gdk.Texture | null {
    const cached = this.cache.get(imagePath);
    if (cached) {
      cached.lastAccessed = Date.now();
      return cached.texture;
    }
    return null;
  }

  /**
   * Clear all cached thumbnails
   */
  clearCache(): void {
    this.cache.clear();
  }

  /**
   * Process thumbnail generation queue
   */
  private async processQueue(): Promise<void> {
    if (this.processing || this.queue.length === 0) {
      return;
    }

    this.processing = true;

    while (this.queue.length > 0) {
      const request = this.queue.shift()!;

      try {
        const texture = await this.generateThumbnail(request.path);

        if (texture) {
          this.cacheThumbnail(request.path, texture);
          this.emit("thumbnail-ready", request.path);
        }

        request.resolve(texture);

        // Small delay to prevent UI blocking
        await new Promise((resolve) => setTimeout(resolve, 10));
      } catch (error) {
        console.error(`Thumbnail generation failed for ${request.path}:`, error);
        request.reject(error);
      }
    }

    this.processing = false;
  }

  /**
   * Generate thumbnail using GdkPixbuf
   */
  private async generateThumbnail(imagePath: string): Promise<Gdk.Texture | null> {
    return new Promise((resolve) => {
      GLib.idle_add(GLib.PRIORITY_LOW, () => {
        try {
          const pixbuf = GdkPixbuf.Pixbuf.new_from_file_at_scale(
            imagePath,
            this.thumbnailWidth,
            this.thumbnailHeight,
            true
          );
          const texture = pixbuf ? Gdk.Texture.new_for_pixbuf(pixbuf) : null;
          resolve(texture);
        } catch (error) {
          console.error(`GdkPixbuf thumbnail generation failed: ${error}`);
          resolve(null);
        }
        return false;
      });
    });
  }

  /**
   * Cache thumbnail in memory
   */
  private cacheThumbnail(path: string, texture: Gdk.Texture): void {
    this.cache.set(path, {
      texture,
      timestamp: Date.now(),
      lastAccessed: Date.now(),
    });

    // Clean up cache if too large
    if (this.cache.size > this.maxCacheSize) {
      this.cleanupCache();
    }
  }

  /**
   * Remove least recently used thumbnails
   */
  private cleanupCache(): void {
    const entries = Array.from(this.cache.entries());
    entries.sort((a, b) => a[1].lastAccessed - b[1].lastAccessed);

    const toRemove = this.cache.size - Math.floor(this.maxCacheSize * 0.8); // Remove 20%
    for (let i = 0; i < toRemove && i < entries.length; i++) {
      this.cache.delete(entries[i][0]);
    }
  }
}