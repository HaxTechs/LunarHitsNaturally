import GLib from "gi://GLib";
import { execAsync } from "ags/process";
import type { ThemeProperties } from "../types";

/**
 * Applies Material You themes using matugen
 */
export class ThemeApplicator {
  private readonly CONFIG_DIR = `${GLib.get_home_dir()}/.config`;
  private readonly matugenConfig = `${this.CONFIG_DIR}/matugen/config.toml`;

  /**
   * Apply theme using matugen
   */
  async applyTheme(imagePath: string, theme: ThemeProperties): Promise<void> {
    const matugen = GLib.find_program_in_path("matugen");
    if (!matugen) {
      console.warn("⚠️ matugen not found, skipping theme generation");
      throw new Error("matugen not found in PATH");
    }

    try {
      console.log(`🎨 Applying theme: ${theme.mode} ${theme.scheme}`);

      const command = `${matugen} image "${imagePath}" --type "${theme.scheme}" --mode "${theme.mode}" --source-color-index 0 --json hex -c "${this.matugenConfig}"`;
      
      await execAsync(command);

      console.log("✅ Matugen theme generated");

      // Reload AGS styles
      await this.reloadStyles();

      // Send notification
      await this.sendNotification(imagePath, theme);
    } catch (error) {
      console.error("❌ Failed to apply theme:", error);
      throw error;
    }
  }

  /**
   * Reload SCSS styles
   */
  private async reloadStyles(): Promise<void> {
    try {
      const scssPath = `${this.CONFIG_DIR}/ags/src/style/index.scss`;
      const cssPath = `${this.CONFIG_DIR}/ags/src/style/styles.css`;

      // Compile SCSS to CSS
      await execAsync(`sass "${scssPath}" "${cssPath}"`);
      
      console.log("✅ Styles reloaded");
    } catch (error) {
      console.warn("⚠️ Style reload failed:", error);
    }
  }

  /**
   * Send notification about theme change
   */
  private async sendNotification(imagePath: string, theme: ThemeProperties): Promise<void> {
    const notifySend = GLib.find_program_in_path("notify-send");
    if (!notifySend) return;

    const basename = GLib.path_get_basename(imagePath);
    const message = `Theme: ${theme.mode} ${theme.scheme}`;

    try {
      await execAsync(
        `${notifySend} "Wallpaper & Colors Updated" "Image: ${basename}\n${message}" -i ${imagePath}`
      );
    } catch {
      // Ignore notification errors
    }
  }
}
