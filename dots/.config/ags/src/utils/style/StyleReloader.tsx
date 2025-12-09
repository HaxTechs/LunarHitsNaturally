import { execAsync } from "ags/process";
import GLib from "gi://GLib";
import app from "ags/gtk4/app";


export class StyleReloader {
  private mainScss: string;
  private mainCss: string;
  private styleDir: string;
  private isCompiling = false;

  constructor() {
    this.styleDir = `${GLib.get_user_config_dir()}/ags/src/style`;
    this.mainScss = `${this.styleDir}/index.scss`;
    this.mainCss = `${this.styleDir}/styles.css`;
  }

  /**
   * Initialize CSS hot reload system
   */
  async initialize(): Promise<void> {
    console.log("🔄 Initializing CSS hot reload system...");

    try {
      // Initial compilation
      await this.compileScss();

      // Apply initial CSS
      await this.applyCss();

      // Start file watching for SCSS changes
      await this.startWatching();

      console.log("✅ CSS hot reload system initialized");
    } catch (error) {
      console.error("❌ Failed to initialize CSS hot reload:", error);
    }
  }

  /**
   * Compile SCSS to CSS
   */
  async compileScss(): Promise<void> {
    if (this.isCompiling) {
      console.log("⚠️ CSS compilation already in progress, skipping...");
      return;
    }

    this.isCompiling = true;

    try {
      console.log(`📝 Compiling SCSS: ${this.mainScss} → ${this.mainCss}`);

      const output = await execAsync(`sass "${this.mainScss}" "${this.mainCss}"`);
      
      if (output.trim()) {
        console.log("📦 Sass output:", output);
      }

      console.log("✅ SCSS compilation successful");

    } catch (error) {
      console.error("❌ SCSS compilation failed:", error);
      throw error;
    } finally {
      this.isCompiling = false;
    }
  }

  /**
   * Apply CSS to the application
   */
  async applyCss(): Promise<void> {
    try {
      console.log(`🎨 Applying CSS: ${this.mainCss}`);

      // Apply CSS using AGS app method
      app.apply_css(this.mainCss, true);

      console.log("✅ CSS applied successfully");

    } catch (error) {
      console.error("❌ CSS application failed:", error);
      throw error;
    }
  }

  /**
   * Start watching for SCSS file changes
   */
  private async startWatching(): Promise<void> {
    try {
      // Watch style directory and subdirectories for changes
      const dirs = [
        `${this.styleDir}/abstracts`,
        `${this.styleDir}/base`,
        `${this.styleDir}/components`,
        `${this.styleDir}/layouts`,
        `${this.styleDir}/material`
      ];

      for (const dir of dirs) {
        this.watchDirectory(dir);
      }

      console.log("👁️ File watching initialized");

    } catch (error) {
      console.error("❌ Failed to start file watching:", error);
    }
  }

  /**
   * Watch a directory for file changes
   */
  private watchDirectory(dir: string): void {
    try {
      // Start periodic checking for this directory
      this.startPeriodicCheck(dir);
    } catch (error) {
      console.warn(`⚠️ Failed to watch directory ${dir}:`, error);
    }
  }

  /**
   * Start periodic file change checking
   */
  private startPeriodicCheck(dir: string): void {
    const checkInterval = 2000; // Check every 2 seconds
    let lastCheck = Math.floor(Date.now() / 1000);

    const checkFiles = async () => {
      try {
        const currentTime = Math.floor(Date.now() / 1000);
        
        // Check if any SCSS files were modified since last check
        const findCmd = `find "${dir}" -name "*.scss" -type f -newermt "@${lastCheck}" 2>/dev/null || true`;
        const output = await execAsync(findCmd);
        
        if (output.trim()) {
          const changedFiles = output.trim().split('\n').filter(f => f.trim());
          if (changedFiles.length > 0) {
            console.log(`📁 Detected ${changedFiles.length} changed file(s) in ${dir}`);
            await this.handleFileChange();
          }
        }
        
        lastCheck = currentTime;
      } catch (error) {
        // Silently fail - don't spam console with watch errors
      }
    };

    // Use setInterval for periodic checking
    setInterval(() => {
      checkFiles();
    }, checkInterval);
  }

  /**
   * Handle file change - recompile and apply CSS
   */
  private async handleFileChange(): Promise<void> {
    if (this.isCompiling) {
      return; // Already compiling, skip
    }

    try {
      console.log("🔄 File change detected, recompiling CSS...");

      // Small delay to avoid multiple rapid compilations
      await new Promise(resolve => setTimeout(resolve, 500));

      await this.compileScss();
      await this.applyCss();

      console.log("✅ CSS hot reload completed");

    } catch (error) {
      console.error("❌ CSS hot reload failed:", error);
    }
  }

  /**
   * Manually trigger CSS reload (useful after matugen)
   */
  async reload(): Promise<void> {
    try {
      console.log("🔄 Manual CSS reload triggered");
      await this.compileScss();
      await this.applyCss();
      console.log("✅ Manual reload completed");
    } catch (error) {
      console.error("❌ Manual CSS reload failed:", error);
    }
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
}

// Export singleton instance
let reloaderInstance: StyleReloader | null = null;

export function getStyleReloader(): StyleReloader {
  if (!reloaderInstance) {
    reloaderInstance = new StyleReloader();
  }
  return reloaderInstance;
}