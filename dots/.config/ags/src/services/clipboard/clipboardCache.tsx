import GLib from "gi://GLib";
import Gio from "gi://Gio";
import { ClipboardItem, ClipboardCache as CacheData } from "./types";

const CACHE_VERSION = 1;
const CACHE_DIR = `${GLib.get_user_cache_dir()}/lunar/clipboard`;
const CACHE_FILE = `${CACHE_DIR}/clipboard-cache.json`;
const IMAGES_DIR = `${CACHE_DIR}/images`;
const MAX_AGE_DAYS = 30;
const ORIGINAL_KEEP_HOURS = 48;

export class ClipboardCache {
  private cacheDir: string;
  private cacheFile: string;
  private imagesDir: string;

  constructor() {
    this.cacheDir = CACHE_DIR;
    this.cacheFile = CACHE_FILE;
    this.imagesDir = IMAGES_DIR;

    this.ensureDirectories();
  }

  private ensureDirectories(): void {
    try {
      GLib.mkdir_with_parents(this.cacheDir, 0o755);
      GLib.mkdir_with_parents(this.imagesDir, 0o755);
    } catch (error) {
      console.error("[ClipboardCache] Failed to create directories:", error);
    }
  }

  /**
   * cache on disk
   */
  async load(): Promise<ClipboardItem[]> {
    try {
      const file = Gio.File.new_for_path(this.cacheFile);

      if (!file.query_exists(null)) {
        console.log("[ClipboardCache] No cache file found, starting fresh");
        return [];
      }

      const [success, contents] = file.load_contents(null);
      if (!success) {
        throw new Error("Failed to read cache file");
      }

      const decoder = new TextDecoder("utf-8");
      const json = decoder.decode(contents);
      const cache: CacheData = JSON.parse(json);

      if (cache.version !== CACHE_VERSION) {
        console.warn("[ClipboardCache] Cache version mismatch, clearing");
        return [];
      }

      console.log(`[ClipboardCache] Loaded ${cache.items.length} items from cache`);
      return cache.items;
    } catch (error) {
      console.error("[ClipboardCache] Failed to load cache:", error);
      return [];
    }
  }

  /**
   * Save clipboard items to disk
   */
  async save(items: ClipboardItem[]): Promise<void> {
    try {
      const cache: CacheData = {
        version: CACHE_VERSION,
        items: items,
        lastCleanup: Date.now(),
      };

      const json = JSON.stringify(cache, null, 2);
      const file = Gio.File.new_for_path(this.cacheFile);

      file.replace_contents(
        json,
        null,
        false,
        Gio.FileCreateFlags.REPLACE_DESTINATION,
        null
      );

      console.log(`[ClipboardCache] Saved ${items.length} items to cache`);
    } catch (error) {
      console.error("[ClipboardCache] Failed to save cache:", error);
    }
  }

  /**
   * Clean up logic
   */
  async cleanup(items: ClipboardItem[]): Promise<ClipboardItem[]> {
    const now = Date.now();
    const maxAge = MAX_AGE_DAYS * 24 * 60 * 60 * 1000;
    const originalMaxAge = ORIGINAL_KEEP_HOURS * 60 * 60 * 1000;

    const cleanedItems: ClipboardItem[] = [];

    for (const item of items) {
      const age = now - item.timestamp;

      // Delete items older than 30 days
      if (age > maxAge) {
        console.log(`[ClipboardCache] Deleting old item: ${item.id}`);
        this.deleteItemFiles(item);
        continue;
      }

      // Delete original images older than 48h (keep thumbnail)
      if (item.type === "image" && item.originalPath && age > originalMaxAge) {
        console.log(`[ClipboardCache] Deleting old original: ${item.id}`);
        this.deleteFile(item.originalPath);
        item.originalPath = undefined;
      }

      cleanedItems.push(item);
    }

    console.log(`[ClipboardCache] Cleanup: ${items.length} -> ${cleanedItems.length} items`);
    return cleanedItems;
  }

  /**
   * Delete all files associated with an item
   */
  private deleteItemFiles(item: ClipboardItem): void {
    if (item.thumbnailPath) {
      this.deleteFile(item.thumbnailPath);
    }
    if (item.originalPath) {
      this.deleteFile(item.originalPath);
    }
  }

  /**
   * Delete a single file
   */
  private deleteFile(path: string): void {
    try {
      const file = Gio.File.new_for_path(path);
      if (file.query_exists(null)) {
        file.delete(null);
      }
    } catch (error) {
      console.error(`[ClipboardCache] Failed to delete file ${path}:`, error);
    }
  }

  /**
   * Get path for storing image thumbnail
   */
  getThumbnailPath(itemId: string): string {
    return `${this.imagesDir}/${itemId}_thumb.png`;
  }

  /**
   * Get path for storing original image (temporary)
   */
  getOriginalPath(itemId: string): string {
    return `${this.imagesDir}/${itemId}_original.png`;
  }
}