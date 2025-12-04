import { execAsync } from "ags/process";
import GLib from "gi://GLib";
import { ThemeProperties, WallpaperSetResult, ThemeApplicationResult } from "./types";

/**
 * ThemeManager - Handles wallpaper application and theme generation
 */
export class ThemeManager {
  private readonly CONFIG_DIR = `${GLib.get_home_dir()}/.config`;
  private readonly HYPR_SCRIPTS = `${this.CONFIG_DIR}/hypr/hyprland/scripts`;

  /**
   * Apply wallpaper and generate theme
   */
  async applyWallpaper(wallpaperPath: string): Promise<ThemeApplicationResult> {
    try {
      console.log(`📸 Applying wallpaper: ${wallpaperPath}`);

      // Step 1: Set wallpaper
      const setResult = await this.setWallpaper(wallpaperPath);
      
      if (!setResult.success) {
        throw setResult.error || new Error("Failed to set wallpaper");
      }

      // Step 2: Generate and apply theme
      const themeResult = await this.generateTheme(wallpaperPath);

      console.log("✅ Wallpaper and theme applied successfully");

      return {
        success: true,
        wallpaperPath,
        theme: themeResult,
      };

    } catch (error) {
      console.error("❌ Failed to apply wallpaper:", error);
      return {
        success: false,
        error: error as Error,
        wallpaperPath,
      };
    }
  }


  private async setWallpaper(wallpaperPath: string): Promise<WallpaperSetResult> {
    try {
      await execAsync(`${this.HYPR_SCRIPTS}/wallpaper.sh set "${wallpaperPath}"`);
      console.log("✅ Wallpaper set via wallpaper.sh");
      return { success: true, method: "script" };
    } catch (error) {
      console.warn("⚠️ wallpaper.sh failed:", error);
    }

    try {
      await execAsync([
        "swww", "img", wallpaperPath,
        "--transition-fps", "60",
        "--transition-type", "wipe",
        "--transition-duration", "1"
      ]);
      console.log("✅ Wallpaper set via swww");
      return { success: true, method: "swww" };
    } catch (error) {
      console.warn("⚠️ swww failed:", error);
    }

    try {
      await execAsync(`hyprctl hyprpaper preload "${wallpaperPath}"`);
      await execAsync(`hyprctl hyprpaper wallpaper ",${wallpaperPath}"`);
      console.log("✅ Wallpaper set via hyprpaper");
      return { success: true, method: "hyprpaper" };
    } catch (error) {
      console.error("❌ All wallpaper methods failed");
      return {
        success: false,
        error: new Error("No wallpaper setter available"),
      };
    }
  }

  /**
   * Generate theme using matugen
   */
  private async generateTheme(wallpaperPath: string): Promise<ThemeProperties> {
    try {
      console.log("🎨 Generating theme with matugen...");

      // Run matugen
      await execAsync([
        "matugen",
        "image", wallpaperPath,
        "--mode", "dark", // Can be made configurable
        "--type", "scheme-tonal-spot",
        "--json", "hex"
      ]);

      // Reload AGS styles
      await this.reloadStyles();

      // TODO: Parse matugen output for theme properties
      // For now, return default values
      return {
        tone: 50,
        chroma: 50,
        mode: "dark",
        scheme: "scheme-tonal-spot",
      };

    } catch (error) {
      console.error("❌ Matugen theme generation failed:", error);
      throw error;
    }
  }

  /**
   * Reload AGS styles
   */
  private async reloadStyles(): Promise<void> {
    try {
      const scssPath = `${this.CONFIG_DIR}/ags/src/style/styles.scss`;
      const cssPath = `${this.CONFIG_DIR}/ags/src/style/styles.css`;

      // Compile SCSS
      await execAsync(`sass ${scssPath} ${cssPath}`);

      // Reload CSS (this would be handled by AGS app.apply_css)
      console.log("✅ Styles reloaded");

    } catch (error) {
      console.warn("⚠️ Style reload failed:", error);
    }
  }

  /**
   * Set random wallpaper
   */
  async setRandomWallpaper(): Promise<void> {
    try {
      await execAsync(`${this.HYPR_SCRIPTS}/wallpaper.sh random`);
      console.log("✅ Random wallpaper set");
    } catch (error) {
      console.error("❌ Random wallpaper failed:", error);
      throw error;
    }
  }

  /**
   * Cycle to next wallpaper
   */
  async cycleWallpaper(): Promise<void> {
    try {
      await execAsync(`${this.HYPR_SCRIPTS}/wallpaper.sh cycle`);
      console.log("✅ Wallpaper cycled");
    } catch (error) {
      console.error("❌ Wallpaper cycle failed:", error);
      throw error;
    }
  }
}