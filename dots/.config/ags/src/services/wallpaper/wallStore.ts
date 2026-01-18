import GObject from "ags/gobject";
import Gio from "gi://Gio";
import GLib from "gi://GLib";
import { Gdk } from "ags/gtk4";
import { register, property, signal } from "ags/gobject";
import { FileSystemScanner } from "./wallScanner";
import { WallpaperSetter } from "./wallSetter";
import { ThemeAnalyzer } from "././theme/ThemeAnalyzer";
import { ThemeApplicator } from "./theme/ThemeApplicator";
import { ThumbnailManager } from "./ThumpMan";
import { LRUCache } from "./LRUcache";
import type { WallpaperItem, ThemeProperties, ThemeMode, ThemeScheme } from "./types";

/**
 * Main wallpaper management service
 * Handles scanning, theming, and wallpaper application
 */
@register({ GTypeName: "WallpaperStore" })
export class WallpaperStore extends GObject.Object {
  // Reactive properties
  @property(Array) wallpapers: WallpaperItem[] = [];
  @property(String) currentWallpaperPath: string = "";
  @property(String) manualMode: ThemeMode = "auto";
  @property(String) manualScheme: ThemeScheme = "auto";

  // Signals
  @signal([Array], GObject.TYPE_NONE, { default: false })
  wallpapersChanged(wallpapers: WallpaperItem[]): undefined {}

  @signal([String], GObject.TYPE_NONE, { default: false })
  wallpaperSet(path: string): undefined {}

  @signal([String, String], GObject.TYPE_NONE, { default: false })
  themeSettingsChanged(mode: string, scheme: string): undefined {}

  @signal([Object], GObject.TYPE_NONE, { default: false })
  wallpaperHover(wallpaper: any): undefined {}

  // Services
  private fileScanner: FileSystemScanner;
  private wallpaperSetter: WallpaperSetter;
  private themeAnalyzer: ThemeAnalyzer;
  private themeApplicator: ThemeApplicator;
  private thumbnailManager: ThumbnailManager;
  private themeCache: LRUCache<ThemeProperties>;

  // Configuration
  private readonly wallpaperDir: string;
  private readonly maxCacheSize: number = 50;

  constructor(wallpaperDir?: string) {
    super();

    // Default wallpaper directory
    this.wallpaperDir = wallpaperDir || `${GLib.get_home_dir()}/Pictures/Wallpapers`;

    // Initialize services
    this.fileScanner = new FileSystemScanner();
    this.wallpaperSetter = new WallpaperSetter();
    this.themeAnalyzer = new ThemeAnalyzer();
    this.themeApplicator = new ThemeApplicator();
    this.thumbnailManager = new ThumbnailManager(100);
    this.themeCache = new LRUCache(this.maxCacheSize);

    // Load wallpapers on startup
    this.loadWallpapers();
  }

  /**
   * Load wallpapers from filesystem
   */
  loadWallpapers(): void {
    try {
      console.log(`🔍 Scanning wallpapers in: ${this.wallpaperDir}`);

      const items = this.fileScanner.scan(this.wallpaperDir, {
        includeHidden: false,
        maxDepth: 2,
      });

      this.wallpapers = items;
      this.emit("wallpapers-changed", items);

      console.log(`✅ Loaded ${items.length} wallpapers`);
    } catch (error) {
      console.error("❌ Failed to load wallpapers:", error);
      this.wallpapers = [];
      this.emit("wallpapers-changed", []);
    }
  }

  /**
   * Set wallpaper and apply theme
   */
  async setWallpaper(file: Gio.File): Promise<void> {
    const imagePath = file.get_path();
    if (!imagePath) {
      throw new Error("Could not get file path for wallpaper");
    }

    // Don't re-apply the same wallpaper
    if (this.currentWallpaperPath === imagePath) {
      console.log("⏭️  Same wallpaper already set, skipping");
      return;
    }

    try {
      console.log(`🎨 Setting wallpaper: ${GLib.path_get_basename(imagePath)}`);

      // Determine theme settings
      const needsAutoMode = this.manualMode === "auto";
      const needsAutoScheme = this.manualScheme === "auto";

      let scheme: string;
      let mode: string;

      if (!needsAutoMode && !needsAutoScheme) {
        // Use manual settings
        scheme = this.manualScheme;
        mode = this.manualMode;
      } else {
        // Check cache or analyze
        const cached = this.themeCache.get(imagePath);

        if (cached) {
          scheme = needsAutoScheme ? cached.scheme : this.manualScheme;
          mode = needsAutoMode ? cached.mode : this.manualMode;
        } else {
          // Analyze image
          const analyzed = await this.themeAnalyzer.analyzeImage(imagePath);
          this.themeCache.set(imagePath, analyzed);

          scheme = needsAutoScheme ? analyzed.scheme : this.manualScheme;
          mode = needsAutoMode ? analyzed.mode : this.manualMode;
        }
      }

      // ✅ Set wallpaper with scheme and mode (uses wallpaper.sh script)
      const setResult = await this.wallpaperSetter.setWallpaper(imagePath, scheme, mode);
      
      if (!setResult.success) {
        throw setResult.error || new Error("Failed to set wallpaper");
      }

      // Update current wallpaper
      this.currentWallpaperPath = imagePath;
      this.emit("wallpaper-set", imagePath);

      console.log(`✅ Wallpaper and theme applied: ${mode} ${scheme}`);
    } catch (error) {
      console.error("❌ Failed to set wallpaper:", error);
      throw error;
    }
  }

  /**
   * Set manual theme mode
   */
  setManualMode(mode: ThemeMode): void {
    if (this.manualMode !== mode) {
      this.manualMode = mode;
      this.emit("theme-settings-changed", mode, this.manualScheme);

      // Re-apply wallpaper with new mode (wallpaper.sh will regenerate theme)
      if (this.currentWallpaperPath) {
        const file = Gio.File.new_for_path(this.currentWallpaperPath);
        // Clear current path temporarily to force re-application
        const tempPath = this.currentWallpaperPath;
        this.currentWallpaperPath = "";
        this.setWallpaper(file).catch((error) => {
          console.error("Failed to apply theme:", error);
          this.currentWallpaperPath = tempPath;
        });
      }
    }
  }

  /**
   * Set manual theme scheme
   */
  setManualScheme(scheme: ThemeScheme): void {
    if (this.manualScheme !== scheme) {
      this.manualScheme = scheme;
      this.emit("theme-settings-changed", this.manualMode, scheme);

      // Re-apply wallpaper with new scheme (wallpaper.sh will regenerate theme)
      if (this.currentWallpaperPath) {
        const file = Gio.File.new_for_path(this.currentWallpaperPath);
        // Clear current path temporarily to force re-application
        const tempPath = this.currentWallpaperPath;
        this.currentWallpaperPath = "";
        this.setWallpaper(file).catch((error) => {
          console.error("Failed to apply theme:", error);
          this.currentWallpaperPath = tempPath;
        });
      }
    }
  }

  /**
   * Set random wallpaper
   */
  async setRandomWallpaper(): Promise<void> {
    if (this.wallpapers.length === 0) {
      throw new Error("No wallpapers available");
    }

    // Filter out current wallpaper
    const available = this.wallpapers.filter((w) => w.path !== this.currentWallpaperPath);

    if (available.length === 0) {
      console.log("⏭️  Only one wallpaper available");
      return;
    }

    const randomIndex = Math.floor(Math.random() * available.length);
    const randomWallpaper = available[randomIndex];

    await this.setWallpaper(randomWallpaper.file);
  }

  /**
   * Get thumbnail for image
   */
  async getThumbnail(imagePath: string): Promise<Gdk.Texture | null> {
    return this.thumbnailManager.getThumbnail(imagePath);
  }

  /**
   * Refresh wallpaper list
   */
  refresh(): void {
    this.loadWallpapers();
  }

  /**
   * Clear theme cache
   */
  clearThemeCache(): void {
    this.themeCache.clear();
    console.log("🧹 Theme cache cleared");
  }

  /**
   * Dispose and cleanup
   */
  dispose(): void {
    this.wallpaperSetter.dispose();
    this.thumbnailManager.clearCache();
    this.themeCache.clear();
  }
}