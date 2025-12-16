import GObject from "ags/gobject";
import { Gdk, Gtk } from "ags/gtk4";
import { register, property, signal } from "ags/gobject";
import GLib from "gi://GLib";
import { WallpaperScanner } from "./WallpaperScanner";
import { ThemeManager } from "./ThemeManager";
import { ThumbnailCache } from "./ThumbnailCache";
import { WallpaperItem } from "./types";
import Gio from "gi://Gio";

/**
 * WallpaperCoordinator - singleton for wallpaper management
 */
@register({ GTypeName: "WallpaperCoordinator" })
export class WallpaperCoordinator extends GObject.Object {
  private static instance: WallpaperCoordinator | null = null;

  
  // REACTIVE PROPERTIES - These auto-update the UI
  
  
  @property(Boolean) isVisible: boolean = false;
  @property(Boolean) isLoading: boolean = false;
  @property(Boolean) hasWallpapers: boolean = false;
  @property(String) searchText: string = "";
  @property(Number) selectedIndex: number = 0;
  @property(Boolean) hasNavigated: boolean = false;
  
  @property(Array) wallpapers: WallpaperItem[] = [];
  @property(Array) filteredWallpapers: WallpaperItem[] = [];
  @property(Array) previewColors: string[] = [];
  
  @property(String) errorMessage: string = "";
  @property(String) currentWallpaperPath: string = "";

  // SERVICES - Lazy loaded
  private cacheDir: string = `${GLib.get_home_dir()}/.cache/lunar/wallpapers`;
  private cacheFile: string = `${this.cacheDir}/wallpaper-cache.json`;
  private scanner: WallpaperScanner | null = null;
  private themeManager: ThemeManager | null = null;
  private thumbnailCache: ThumbnailCache | null = null;
  
  // Window references
  private windowRef: Gtk.Window | null = null;
  private searchEntryRef: Gtk.Entry | null = null;
  private scrolledWindowRef: Gtk.ScrolledWindow | null = null;
  
  // Debounce timer
  private searchDebounceTimer: any = null;
  private isApplyingWallpaper: boolean = false;

  // SIGNALS - Events that the UI can listen to
  
  @signal([Array], GObject.TYPE_NONE, { default: false })
  wallpapersChanged(wallpapers: WallpaperItem[]): undefined {}

  @signal([String], GObject.TYPE_NONE, { default: false })
  wallpaperApplied(path: string): undefined {}

  @signal([String], GObject.TYPE_NONE, { default: false })
  errorOccurred(message: string): undefined {}

  
  // SINGLETON PATTERN
  
  
  constructor() {
    super();
    console.log("🎨 WallpaperCoordinator initialized");
  }

  static getInstance(): WallpaperCoordinator {
    if (!WallpaperCoordinator.instance) {
      WallpaperCoordinator.instance = new WallpaperCoordinator();
    }
    return WallpaperCoordinator.instance;
  }

  
  // SERVICE INITIALIZATION (Lazy)
  
  
  private initializeServices(): void {
    if (!this.scanner) {
      this.scanner = new WallpaperScanner();
    }
    if (!this.themeManager) {
      this.themeManager = new ThemeManager();
    }
    if (!this.thumbnailCache) {
      this.thumbnailCache = new ThumbnailCache();
    }
  }

  
  // WALLPAPER LOADING
  /**
 * Load wallpapers from cache if available
 */
private async loadFromCache(): Promise<WallpaperItem[] | null> {
  try {
    // Check if cache file exists
    const file = Gio.File.new_for_path(this.cacheFile);
    if (!file.query_exists(null)) {
      return null;
    }

    // Read cache file
    const [success, contents] = file.load_contents(null);
    if (!success) {
      return null;
    }

    // Parse JSON
    const decoder = new TextDecoder();
    const json = decoder.decode(contents);
    const cached = JSON.parse(json);

    // Validate cache structure
    if (!Array.isArray(cached.wallpapers)) {
      return null;
    }

    console.log(`✅ Loaded ${cached.wallpapers.length} wallpapers from cache`);
    return cached.wallpapers;

  } catch (error) {
    console.warn("⚠️ Failed to load cache:", error);
    return null;
  }
}

/**
 * Save wallpapers to cache
 */
private async saveToCache(wallpapers: WallpaperItem[]): Promise<void> {
  try {
    // Ensure cache directory exists
    const dir = Gio.File.new_for_path(this.cacheDir);
    if (!dir.query_exists(null)) {
      dir.make_directory_with_parents(null);
    }

    // Write cache file
    const cacheData = {
      version: 1,
      timestamp: Date.now(),
      wallpapers: wallpapers
    };

    const file = Gio.File.new_for_path(this.cacheFile);
    const contents = JSON.stringify(cacheData, null, 2);
    file.replace_contents(
      new TextEncoder().encode(contents),
      null,
      false,
      Gio.FileCreateFlags.REPLACE_DESTINATION,
      null
    );

    console.log(`💾 Saved ${wallpapers.length} wallpapers to cache`);

  } catch (error) {
    console.warn("⚠️ Failed to save cache:", error);
  }
}
  
  async loadWallpapers(): Promise<void> {
  if (this.isLoading) {
    console.log("⏳ Already loading wallpapers");
    return;
  }

  this.isLoading = true;
  this.errorMessage = "";

  try {
    const cachedWallpapers = await this.loadFromCache();
    
    if (cachedWallpapers && cachedWallpapers.length > 0) {
      console.log(`⚡ Using cached wallpapers (${cachedWallpapers.length})`);
      this.wallpapers = cachedWallpapers;
      this.filteredWallpapers = cachedWallpapers;
      this.hasWallpapers = true;
      this.emit("wallpapers-changed", cachedWallpapers);
      
      if (cachedWallpapers.length > 0) {
        this.updatePreviewColors(cachedWallpapers[0]);
      }
      
      this.isLoading = false;
      return; // EXIT EARLY 
    }

    // NO CACHE - Scan from disk
    console.log("🔍 No cache found, scanning wallpapers...");
    this.initializeServices();

    if (!this.scanner) {
      throw new Error("Scanner not initialized");
    }

    const foundWallpapers = await this.scanner.scanWallpapers();

    if (foundWallpapers.length === 0) {
      this.errorMessage = "No wallpapers found. Check your wallpaper directories.";
      this.wallpapers = [];
      this.filteredWallpapers = [];
      this.hasWallpapers = false;
      this.emit("wallpapers-changed", []);
      return;
    }

    // Extract colors in parallel
    await Promise.allSettled(
      foundWallpapers.map(async (wallpaper) => {
        try {
          await this.scanner!.extractPreviewColors(wallpaper);
        } catch (error) {
          console.warn(`Color extraction failed for ${wallpaper.name}:`, error);
        }
      })
    );

    this.wallpapers = foundWallpapers;
    this.filteredWallpapers = foundWallpapers;
    this.hasWallpapers = true;
    
    this.emit("wallpapers-changed", foundWallpapers);
    
    if (foundWallpapers.length > 0) {
      this.updatePreviewColors(foundWallpapers[0]);
    }

    // SAVE TO CACHE FOR NEXT TIME! 
    await this.saveToCache(foundWallpapers);

    console.log(`Loaded ${foundWallpapers.length} wallpapers`);

  } catch (error) {
    console.error("Failed to load wallpapers:", error);
    this.errorMessage = `Failed to load wallpapers: ${error}`;
    this.emit("error-occurred", this.errorMessage);
  } finally {
    this.isLoading = false;
  }
}

  
  // SEARCH & FILTERING
  
  
  async setSearchText(text: string): Promise<void> {
    if (this.searchText !== text) {
      this.searchText = text;
      this.resetSelection();

      // Clear existing timer
      if (this.searchDebounceTimer) {
        GLib.source_remove(this.searchDebounceTimer);
      }

      // Debounce search
      this.searchDebounceTimer = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 150, () => {
        this.performSearch(text);
        return false;
      });
    }
  }

  private performSearch(query: string): void {
    const trimmedQuery = query.trim().toLowerCase();

    if (!trimmedQuery) {
      this.filteredWallpapers = this.wallpapers;
      this.selectedIndex = 0;
      return;
    }

    const filtered = this.wallpapers.filter(wallpaper =>
      wallpaper.name.toLowerCase().includes(trimmedQuery)
    );

    this.filteredWallpapers = filtered;
    this.selectedIndex = 0;

    // Update preview for first result
    if (filtered.length > 0) {
      this.updatePreviewColors(filtered[0]);
    }
  }

  clearSearch(): void {
    this.searchText = "";
    this.filteredWallpapers = this.wallpapers;
    this.resetSelection();
  }

  
  // SELECTION & NAVIGATION
  
  
  private resetSelection(): void {
    this.selectedIndex = 0;
    this.hasNavigated = false;
  }

  /**
   * Move selection vertically (up/down)
   */
  moveSelection(direction: 1 | -1, itemsPerRow: number = 3): boolean {
    if (this.filteredWallpapers.length === 0) return false;

    if (!this.hasNavigated) {
      this.hasNavigated = true;
      return true;
    }

    const newIndex = this.selectedIndex + (direction * itemsPerRow);
    const maxIndex = this.filteredWallpapers.length - 1;

    // Clamp to valid range
    this.selectedIndex = Math.max(0, Math.min(newIndex, maxIndex));

    // Update preview and scroll
    const selected = this.filteredWallpapers[this.selectedIndex];
    if (selected) {
      this.updatePreviewColors(selected);
      this.scrollToSelected();
    }

    return true;
  }

  /**
   * Move selection horizontally (left/right)
   */
  moveSelectionHorizontal(direction: 1 | -1): boolean {
    if (this.filteredWallpapers.length === 0) return false;

    if (!this.hasNavigated) {
      this.hasNavigated = true;
      return true;
    }

    const newIndex = this.selectedIndex + direction;
    const maxIndex = this.filteredWallpapers.length - 1;

    // Wrap around if needed
    if (newIndex < 0) {
      this.selectedIndex = maxIndex;
    } else if (newIndex > maxIndex) {
      this.selectedIndex = 0;
    } else {
      this.selectedIndex = newIndex;
    }

    // Update preview and scroll
    const selected = this.filteredWallpapers[this.selectedIndex];
    if (selected) {
      this.updatePreviewColors(selected);
      this.scrollToSelected();
    }

    return true;
  }

  /**
   * Scroll to make selected item visible
   */
  private scrollToSelected(): void {
    if (this.scrolledWindowRef) {
      const ITEMS_PER_ROW = 3;
      const ITEM_HEIGHT = 200; // Approximate
      const ROW_SPACING = 12;
      
      const row = Math.floor(this.selectedIndex / ITEMS_PER_ROW);
      const scrollPosition = row * (ITEM_HEIGHT + ROW_SPACING);
      
      const vadj = this.scrolledWindowRef.get_vadjustment();
      if (vadj) {
        // Smooth scroll to position
        vadj.set_value(scrollPosition);
      }
    }
  }

  get selectedWallpaper(): WallpaperItem | null {
    return this.filteredWallpapers[this.selectedIndex] || null;
  }

  
  // COLOR PREVIEW
  
  
  updatePreviewColors(wallpaper: WallpaperItem): void {
    if (wallpaper.previewColors && wallpaper.previewColors.length > 0) {
      this.previewColors = wallpaper.previewColors;
    } else {
      this.previewColors = [];
    }
  }

  
  // WALLPAPER APPLICATION
  
async applyWallpaper(wallpaper: WallpaperItem): Promise<void> {
  if (this.isApplyingWallpaper) {
    console.log("⏳ Wallpaper application already in progress");
    return;
  }

  this.isApplyingWallpaper = true;
  this.errorMessage = "";

  try {
    console.log(`🎯 Applying wallpaper: ${wallpaper.name}`);
    
    this.initializeServices();

    if (!this.themeManager) {
      throw new Error("Theme manager not initialized");
    }

    // Apply wallpaper and theme
    const result = await this.themeManager.applyWallpaper(wallpaper.path);
    
    if (!result.success) {
      throw result.error || new Error("Failed to apply wallpaper");
    }

    this.currentWallpaperPath = wallpaper.path;
    this.emit("wallpaper-applied", wallpaper.path);

    console.log("✅ Wallpaper applied successfully");

    // Hide picker
    this.hide();

  } catch (error) {
    console.error("❌ Failed to apply wallpaper:", error);
    this.errorMessage = `Failed to apply wallpaper: ${error}`;
    this.emit("error-occurred", this.errorMessage);
    throw error;
  } finally {
    this.isApplyingWallpaper = false;
    console.log("🔓 Wallpaper lock released");
  }
}

  async applySelectedWallpaper(): Promise<boolean> {
    const selected = this.selectedWallpaper;
    if (selected) {
      await this.applyWallpaper(selected);
      return true;
    }
    return false;
  }

  async setRandomWallpaper(): Promise<void> {
    if (this.wallpapers.length === 0) {
      throw new Error("No wallpapers available");
    }

    const randomIndex = Math.floor(Math.random() * this.wallpapers.length);
    const randomWallpaper = this.wallpapers[randomIndex];

    await this.applyWallpaper(randomWallpaper);
  }

  
  // THUMBNAIL MANAGEMENT
  
  
  async getThumbnail(imagePath: string): Promise<Gdk.Texture | null> {
    this.initializeServices();
    
    if (!this.thumbnailCache) {
      return null;
    }

    return await this.thumbnailCache.getThumbnail(imagePath);
  }

  
  // WINDOW MANAGEMENT
  
  
  set window(window: Gtk.Window | null) {
    this.windowRef = window;
  }

  set searchEntry(entry: Gtk.Entry | null) {
    this.searchEntryRef = entry;
  }

  set scrolledWindow(scrolled: Gtk.ScrolledWindow | null) {
    this.scrolledWindowRef = scrolled;
  }

  show(): void {
    if (this.windowRef) {
      this.isVisible = true;
      this.windowRef.show();
      this.focusSearch();
      
      // Load wallpapers if not loaded yet
      if (this.wallpapers.length === 0) {
        this.loadWallpapers();
      }
    }
  }

  hide(): void {
    if (this.windowRef) {
      this.isVisible = false;
      this.windowRef.hide();
      this.clearSearch();
    }
  }

  toggle(): void {
    if (this.isVisible) {
      this.hide();
    } else {
      this.show();
    }
  }

  focusSearch(): void {
    if (this.searchEntryRef) {
      this.searchEntryRef.grab_focus();
    }
  }

  
  // KEYBOARD HANDLING
  
  
  handleKeyPress({ key, controlMod }: { key: number; controlMod?: boolean }): boolean {
    const { KEY_Escape, KEY_Return, KEY_space, KEY_Down, KEY_Up, KEY_Left, KEY_Right, KEY_Home, KEY_End, KEY_j, KEY_k, KEY_h, KEY_l } = Gdk;

    switch (key) {
      case KEY_Escape:
        this.hide();
        return true;

      case KEY_Return:
      case KEY_space:
        this.applySelectedWallpaper();
        return true;

      case KEY_Down:
      case KEY_j:
        return this.moveSelection(1); // Down

      case KEY_Up:
      case KEY_k:
        return this.moveSelection(-1); // Up

      case KEY_Right:
      case KEY_l:
        return this.moveSelectionHorizontal(1); // Right

      case KEY_Left:
      case KEY_h:
        return this.moveSelectionHorizontal(-1); // Left

      case KEY_Home:
        this.selectedIndex = 0;
        this.hasNavigated = true;
        this.scrollToSelected();
        if (this.filteredWallpapers[0]) {
          this.updatePreviewColors(this.filteredWallpapers[0]);
        }
        return true;

      case KEY_End:
        this.selectedIndex = this.filteredWallpapers.length - 1;
        this.hasNavigated = true;
        this.scrollToSelected();
        const last = this.filteredWallpapers[this.selectedIndex];
        if (last) {
          this.updatePreviewColors(last);
        }
        return true;
    }

    return false;
  }

  
  // REFRESH & CLEANUP
  
  
  async refresh(): Promise<void> {
    await this.loadWallpapers();
  }

  dispose(): void {
    console.log("🧹 Disposing WallpaperCoordinator");

    if (this.searchDebounceTimer) {
      GLib.source_remove(this.searchDebounceTimer);
      this.searchDebounceTimer = null;
    }

    this.scanner = null;
    this.themeManager = null;
    this.thumbnailCache = null;

    if (WallpaperCoordinator.instance === this) {
      WallpaperCoordinator.instance = null;
    }
  }

  /**
 * Clear wallpaper cache (forces re-scan next time)
 */
async clearCache(): Promise<void> {
  try {
    const file = Gio.File.new_for_path(this.cacheFile);
    if (file.query_exists(null)) {
      file.delete(null);
      console.log("Cache cleared");
    }
  } catch (error) {
    console.warn(" Failed to clear cache:", error);
    }
  }
}

