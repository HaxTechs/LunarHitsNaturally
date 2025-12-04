import { execAsync } from "ags/process";
import GLib from "gi://GLib";
import app from "ags/gtk4/app";

/**
 * StyleReloader - Handles SCSS compilation and CSS hot reload
 */
export class StyleReloader {
  private mainScss: string;
  private mainCss: string;
  private styleDir: string;
  private isCompiling = false;

  constructor() {
    this.styleDir = `${GLib.get_user_config_dir()}/ags/style`;
    this.mainScss = `${this.styleDir}/styles.scss`;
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
      console.error("Failed to initialize CSS hot reload:", error);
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
        console.log("Sass output:", output);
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

      // Create a CSS provider
      const provider = `
        @import url("file://${this.mainCss}");
      `;

      // Apply CSS using AGS app method
      app.apply_css(this.mainCss);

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
      // Watch style directory for changes
      const files = [
        `${this.styleDir}/abstracts`,
        `${this.styleDir}/base`,
        `${this.styleDir}/components`,
        `${this.styleDir}/layouts`,
        `${this.styleDir}/material`
      ];

      for (const dir of files) {
        await this.watchDirectory(dir);
      }

      console.log("👁️ File watching initialized");

    } catch (error) {
      console.error("Failed to start file watching:", error);
    }
  }

  /**
   * Watch a directory for file changes
   */
  private async watchDirectory(dir: string): Promise<void> {
    try {
      // Use inotify or similar to watch the directory
      // For simplicity, we'll use a periodic check
      this.startPeriodicCheck(dir);
    } catch (error) {
      console.warn(`Failed to watch directory ${dir}:`, error);
    }
  }

  /**
   * Start periodic file change checking
   */
  private startPeriodicCheck(dir: string): void {
    const checkInterval = 2000; // Check every 2 seconds

    const checkFiles = async () => {
      try {
        // Check for recent modifications
        await this.checkForChanges(dir);
      } catch (error) {
        console.warn("Periodic check failed:", error);
      }

      // Schedule next check (GLib timeout needs to return boolean)
      const scheduleNext = () => {
        checkFiles();
        return GLib.SOURCE_CONTINUE;
      };
      GLib.timeout_add_seconds(GLib.PRIORITY_DEFAULT, checkInterval / 1000, scheduleNext);
    };

    // Start the periodic checking (simplified for now)
    setInterval(() => {
      checkFiles();
    }, checkInterval);
  }

  /**
   * Check for file changes in directory
   */
  private async checkForChanges(dir: string): Promise<void> {
    try {
      // Get list of SCSS files and check modification times
      const findCmd = `find "${dir}" -name "*.scss" -type f`;
      const output = await execAsync(findCmd);
      
      const scssFiles = output.trim().split('\n').filter(file => file.trim());
      
      // Check if any files were modified recently (last 3 seconds)
      for (const file of scssFiles) {
        const statCmd = `stat -c %Y "${file}" 2>/dev/null || echo "0"`;
        const timeOutput = await execAsync(statCmd);
        const modifyTime = parseInt(timeOutput.trim()) || 0;
        
        const currentTime = Math.floor(Date.now() / 1000);
        if (currentTime - modifyTime < 3) {
          console.log(`📁 Detected change in: ${file}`);
          await this.handleFileChange();
          break;
        }
      }
    } catch (error) {
      console.warn("Change detection failed:", error);
    }
  }

  /**
   * Handle file change - recompile and apply CSS
   */
  private async handleFileChange(): Promise<void> {
    try {
      console.log("🔄 File change detected, recompiling CSS...");

      // Small delay to avoid multiple rapid compilations
      await new Promise(resolve => setTimeout(resolve, 500));

      await this.compileScss();
      await this.applyCss();

      console.log("✅ CSS hot reload completed");

    } catch (error) {
      console.error("CSS hot reload failed:", error);
    }
  }

  /**
   * Manually trigger CSS reload
   */
  async reload(): Promise<void> {
    try {
      console.log("🔄 Manual CSS reload triggered");
      await this.handleFileChange();
    } catch (error) {
      console.error("Manual CSS reload failed:", error);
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