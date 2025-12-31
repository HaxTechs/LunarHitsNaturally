import { execAsync } from "ags/process";
import GLib from "gi://GLib";
import Gio from "gi://Gio";
import app from "ags/gtk4/app";

// ============================================================================
// TYPES & INTERFACES
// ============================================================================

interface CompilationResult {
  success: boolean;
  output?: string;
  error?: string;
  duration: number;
  timestamp: number;
}

interface WatchedDirectory {
  path: string;
  monitor: Gio.FileMonitor | null;
  signalId: number | null;
}

interface StyleReloaderStats {
  totalCompilations: number;
  successfulCompilations: number;
  failedCompilations: number;
  totalReloadTime: number;
  averageCompileTime: number;
  lastCompilationTime: number;
  lastError: string | null;
}

// ============================================================================
// ADVANCED STYLE RELOADER CLASS
// ============================================================================

export class StyleReloader {
  private mainScss: string;
  private mainCss: string;
  private styleDir: string;
  private isCompiling = false;
  private pendingCompilation = false;
  private debounceTimer: number | null = null;
  private watchedDirs: Map<string, WatchedDirectory> = new Map();
  private stats: StyleReloaderStats;
  private readonly DEBOUNCE_DELAY = 300; // ms
  private readonly RATE_LIMIT = 250; // ms for file monitor
  
  constructor() {
    this.styleDir = `${GLib.get_user_config_dir()}/ags/src/style`;
    this.mainScss = `${this.styleDir}/index.scss`;
    this.mainCss = `${this.styleDir}/styles.css`;
    
    // Initialize statistics
    this.stats = {
      totalCompilations: 0,
      successfulCompilations: 0,
      failedCompilations: 0,
      totalReloadTime: 0,
      averageCompileTime: 0,
      lastCompilationTime: 0,
      lastError: null,
    };
  }

  /**
   * Initialize CSS hot reload system with proper file monitoring
   */
  async initialize(): Promise<void> {
    console.log("🔄 Initializing Advanced CSS Hot Reload System...");
    console.log(`📁 Style Directory: ${this.styleDir}`);
    console.log(`📝 Main SCSS: ${this.mainScss}`);
    console.log(`🎨 Output CSS: ${this.mainCss}`);

    try {
      // Verify directories exist
      await this.verifyDirectories();

      // Initial compilation
      await this.compileScss();

      // Apply initial CSS
      await this.applyCss();

      // Start GLib file monitoring
      await this.startFileMonitoring();

      console.log("✅ CSS Hot Reload System Initialized Successfully");
      console.log(`⚡ Debounce Delay: ${this.DEBOUNCE_DELAY}ms`);
      console.log(`🎯 Rate Limit: ${this.RATE_LIMIT}ms`);
      this.printStats();

    } catch (error) {
      console.error("❌ Failed to initialize CSS hot reload:", error);
      throw error;
    }
  }

  /**
   * Verify that required directories exist
   */
  private async verifyDirectories(): Promise<void> {
    const dirs = [
      this.styleDir,
      `${this.styleDir}/abstracts`,
      `${this.styleDir}/base`,
      `${this.styleDir}/components`,
      `${this.styleDir}/layouts`,
      `${this.styleDir}/material`,
    ];

    for (const dir of dirs) {
      const dirFile = Gio.File.new_for_path(dir);
      if (!dirFile.query_exists(null)) {
        console.warn(`⚠️  Directory not found: ${dir}`);
      }
    }
  }

  /**
   * Compile SCSS to CSS with comprehensive error handling
   */
  async compileScss(): Promise<CompilationResult> {
    if (this.isCompiling) {
      console.log("⚙️  Compilation already in progress, queuing...");
      this.pendingCompilation = true;
      return {
        success: false,
        error: "Compilation already in progress",
        duration: 0,
        timestamp: Date.now(),
      };
    }

    this.isCompiling = true;
    this.stats.totalCompilations++;
    const startTime = Date.now();

    try {
      console.log(`\n${"=".repeat(60)}`);
      console.log(`📝 Compiling SCSS [${new Date().toLocaleTimeString()}]`);
      console.log(`   Source: ${this.mainScss}`);
      console.log(`   Target: ${this.mainCss}`);
      console.log(`${"=".repeat(60)}`);

      // Compile with sass command
      // --no-source-map: Disable source maps for production
      // --style=expanded: Human-readable output
      // --no-error-css: Don't output CSS on error
      const command = `sass "${this.mainScss}" "${this.mainCss}" --no-source-map --style=expanded --no-error-css`;
      
      const output = await execAsync(command);
      const duration = Date.now() - startTime;
      
      // Update statistics
      this.stats.successfulCompilations++;
      this.stats.lastCompilationTime = duration;
      this.stats.totalReloadTime += duration;
      this.stats.averageCompileTime = 
        this.stats.totalReloadTime / this.stats.successfulCompilations;
      this.stats.lastError = null;

      if (output.trim()) {
        console.log("📦 Sass Output:", output.trim());
      }

      console.log(`✅ Compilation Successful (${duration}ms)`);
      console.log(`${"=".repeat(60)}\n`);

      return {
        success: true,
        output: output.trim(),
        duration,
        timestamp: Date.now(),
      };

    } catch (error: any) {
      const duration = Date.now() - startTime;
      this.stats.failedCompilations++;
      this.stats.lastError = error.message || String(error);
      
      console.error(`\n${"!".repeat(60)}`);
      console.error("❌ SCSS Compilation Failed");
      console.error(`${"!".repeat(60)}`);
      console.error(error);
      console.error(`Duration: ${duration}ms`);
      console.error(`${"!".repeat(60)}\n`);

      // Show notification (optional)
      this.showErrorNotification(error.message || String(error));

      return {
        success: false,
        error: error.message || String(error),
        duration,
        timestamp: Date.now(),
      };

    } finally {
      this.isCompiling = false;

      // Handle pending compilation
      if (this.pendingCompilation) {
        this.pendingCompilation = false;
        console.log("🔄 Processing queued compilation...");
        setTimeout(() => this.compileScss(), 100);
      }
    }
  }

  /**
   * Apply CSS to the application
   */
  async applyCss(): Promise<void> {
    try {
      console.log(`🎨 Applying CSS: ${this.mainCss}`);

      // Check if CSS file exists
      const cssFile = Gio.File.new_for_path(this.mainCss);
      if (!cssFile.query_exists(null)) {
        throw new Error(`CSS file not found: ${this.mainCss}`);
      }

      // Apply CSS using AGS app method
      // Second parameter (true) means reset existing styles
      app.apply_css(this.mainCss, true);

      console.log("✅ CSS Applied Successfully\n");

    } catch (error) {
      console.error("❌ CSS Application Failed:", error);
      throw error;
    }
  }

  /**
   * Start file monitoring using GLib FileMonitor
   */
  private async startFileMonitoring(): Promise<void> {
    try {
      console.log("👁️  Starting File Monitoring...");

      const dirs = [
        this.styleDir,
        `${this.styleDir}/abstracts`,
        `${this.styleDir}/base`,
        `${this.styleDir}/components`,
        `${this.styleDir}/layouts`,
        `${this.styleDir}/material`,
      ];

      for (const dir of dirs) {
        this.setupDirectoryMonitor(dir);
      }

      console.log(`✅ Monitoring ${this.watchedDirs.size} directories`);

    } catch (error) {
      console.error("❌ Failed to start file monitoring:", error);
      throw error;
    }
  }

  /**
   * Setup GLib FileMonitor for a directory
   */
  private setupDirectoryMonitor(dirPath: string): void {
    try {
      const file = Gio.File.new_for_path(dirPath);
      
      // Check if directory exists
      if (!file.query_exists(null)) {
        console.warn(`⚠️  Directory does not exist: ${dirPath}`);
        return;
      }

      // Create file monitor
      const monitor = file.monitor_directory(
        Gio.FileMonitorFlags.WATCH_MOVES,
        null
      );

      if (!monitor) {
        console.warn(`⚠️  Failed to create monitor for: ${dirPath}`);
        return;
      }

      // Set rate limit to avoid excessive notifications
      monitor.set_rate_limit(this.RATE_LIMIT);

      // Connect to changed signal
      const signalId = monitor.connect("changed", (
        _monitor: Gio.FileMonitor,
        file: Gio.File,
        _otherFile: Gio.File | null,
        eventType: Gio.FileMonitorEvent
      ) => {
        this.handleFileChange(file, eventType);
      });

      // Store monitor information
      this.watchedDirs.set(dirPath, {
        path: dirPath,
        monitor,
        signalId,
      });

      console.log(`   ✓ Monitoring: ${dirPath.replace(this.styleDir, ".")}`);

    } catch (error) {
      console.warn(`⚠️  Failed to monitor ${dirPath}:`, error);
    }
  }

  /**
   * Handle file change events with debouncing
   */
  private handleFileChange(
    file: Gio.File,
    eventType: Gio.FileMonitorEvent
  ): void {
    const filePath = file.get_path();
    if (!filePath) return;

    // Only watch .scss files
    if (!filePath.endsWith(".scss")) return;

    // Ignore temporary files and editor backups
    const fileName = file.get_basename();
    if (!fileName) return;
    
    if (
      fileName.startsWith(".") || 
      fileName.endsWith("~") ||
      fileName.endsWith(".swp") ||
      fileName.endsWith(".tmp")
    ) {
      return;
    }

    // Map event types to readable names
    const eventName = this.getEventName(eventType);
    const relativePath = filePath.replace(this.styleDir, ".");

    console.log(`📁 File ${eventName}: ${relativePath}`);

    // Debounce compilation
    this.debouncedCompile();
  }

  /**
   * Get human-readable event name
   */
  private getEventName(eventType: Gio.FileMonitorEvent): string {
    const eventNames: Record<number, string> = {
      [Gio.FileMonitorEvent.CHANGED]: "changed",
      [Gio.FileMonitorEvent.CHANGES_DONE_HINT]: "saved",
      [Gio.FileMonitorEvent.DELETED]: "deleted",
      [Gio.FileMonitorEvent.CREATED]: "created",
      [Gio.FileMonitorEvent.ATTRIBUTE_CHANGED]: "attributes changed",
      [Gio.FileMonitorEvent.MOVED_IN]: "moved in",
      [Gio.FileMonitorEvent.MOVED_OUT]: "moved out",
      [Gio.FileMonitorEvent.RENAMED]: "renamed",
    };
    
    return eventNames[eventType] || `event ${eventType}`;
  }

  /**
   * Debounced compilation to avoid multiple rapid recompilations
   */
  private debouncedCompile(): void {
    // Clear existing timer
    if (this.debounceTimer !== null) {
          clearTimeout(this.debounceTimer as any);

    }

    // Set new timer
    this.debounceTimer = setTimeout(() => {
      this.debounceTimer = null;
      this.triggerReload();
    }, this.DEBOUNCE_DELAY) as any;
  }

  /**
   * Trigger CSS reload (compile + apply)
   */
  private async triggerReload(): Promise<void> {
    if (this.isCompiling) {
      console.log("⚙️  Compilation in progress, queuing reload...");
      this.pendingCompilation = true;
      return;
    }

    try {
      console.log("\n🔄 Triggering CSS Reload...");

      const result = await this.compileScss();
      
      if (result.success) {
        await this.applyCss();
        console.log("✅ Hot Reload Complete");
        this.printStats();
      } else {
        console.error("❌ Hot Reload Failed");
      }

    } catch (error) {
      console.error("❌ Hot Reload Error:", error);
    }
  }

  /**
   * Manually trigger CSS reload
   */
  async reload(): Promise<void> {
    try {
      console.log("\n🔄 Manual CSS Reload Triggered");
      const result = await this.compileScss();
      
      if (result.success) {
        await this.applyCss();
        console.log("✅ Manual Reload Complete");
        this.printStats();
      } else {
        console.error("❌ Manual Reload Failed");
      }

    } catch (error) {
      console.error("❌ Manual CSS Reload Failed:", error);
    }
  }

  /**
   * Show error notification
   */
  private showErrorNotification(error: string): void {
    try {
      // Extract useful error info
      const lines = error.split("\n");
      const errorMsg = lines.find(line => line.includes("Error:")) || error;
      
      execAsync(`notify-send "SCSS Compilation Error" "${errorMsg.substring(0, 100)}" -u critical -i error`).catch(() => {
        // Silently fail if notify-send is not available
      });
    } catch {
      // Ignore notification errors
    }
  }

  /**
   * Print compilation statistics
   */
  printStats(): void {
    console.log("\n📊 Compilation Statistics:");
    console.log(`   Total Compilations: ${this.stats.totalCompilations}`);
    console.log(`   Successful: ${this.stats.successfulCompilations}`);
    console.log(`   Failed: ${this.stats.failedCompilations}`);
    console.log(`   Average Compile Time: ${this.stats.averageCompileTime.toFixed(2)}ms`);
    console.log(`   Last Compile Time: ${this.stats.lastCompilationTime}ms`);
    if (this.stats.lastError) {
      console.log(`   Last Error: ${this.stats.lastError.substring(0, 100)}...`);
    }
    console.log();
  }

  /**
   * Get current statistics
   */
  getStats(): StyleReloaderStats {
    return { ...this.stats };
  }

  /**
   * Clean up resources
   */
  destroy(): void {
    console.log("🧹 Cleaning up Style Reloader...");

    // Cancel debounce timer
    if (this.debounceTimer !== null) {
      clearTimeout(this.debounceTimer as any);
      this.debounceTimer = null;
    }

    // Cancel all file monitors
    for (const [path, watched] of this.watchedDirs.entries()) {
      if (watched.monitor) {
        if (watched.signalId !== null) {
          watched.monitor.disconnect(watched.signalId);
        }
        watched.monitor.cancel();
        console.log(`   ✓ Stopped monitoring: ${path}`);
      }
    }

    this.watchedDirs.clear();
    console.log("✅ Style Reloader Destroyed");
  }

  /**
   * Get current CSS path
   */
  getCurrentCssPath(): string {
    return this.mainCss;
  }

  /**
   * Check if compilation is in progress
   */
  isCurrentlyCompiling(): boolean {
    return this.isCompiling;
  }

  /**
   * Force recompilation even if already compiling
   */
  async forceReload(): Promise<void> {
    console.log("⚡ Force Reload - Waiting for current compilation...");
    
    // Wait for current compilation to finish
    while (this.isCompiling) {
      await new Promise(resolve => setTimeout(resolve, 50));
    }

    await this.reload();
  }
}

// ============================================================================
// SINGLETON INSTANCE
// ============================================================================

let reloaderInstance: StyleReloader | null = null;

/**
 * Get singleton StyleReloader instance
 */
export function getStyleReloader(): StyleReloader {
  if (!reloaderInstance) {
    reloaderInstance = new StyleReloader();
  }
  return reloaderInstance;
}

/**
 * Initialize style reloader (call this on app startup)
 */
export async function initStyleReloader(): Promise<StyleReloader> {
  const reloader = getStyleReloader();
  await reloader.initialize();
  return reloader;
}

/**
 * Clean up style reloader (call this on app shutdown)
 */
export function destroyStyleReloader(): void {
  if (reloaderInstance) {
    reloaderInstance.destroy();
    reloaderInstance = null;
  }
}