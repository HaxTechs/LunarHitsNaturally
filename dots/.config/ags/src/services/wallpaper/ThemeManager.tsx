import { execAsync } from "ags/process";
import GLib from "gi://GLib";
import { ThemeProperties, WallpaperSetResult, ThemeApplicationResult } from "./types";

export type SchemeType = 
  | "scheme-tonal-spot"
  | "scheme-vibrant" 
  | "scheme-monochrome"
  | "scheme-expressive"
  | "scheme-neutral"
  | "scheme-content"
  | "scheme-fidelity";

export type ColorMode = "light" | "dark" | "auto";

interface SchemeMetadata {
  wallpaper: string;
  scheme: SchemeType;
  mode: ColorMode;
  generated_at: string;
}

/**
 * ThemeManager - Wallpaper application and theme generation
 */
export class ThemeManager {
  private readonly CONFIG_DIR = `${GLib.get_home_dir()}/.config`;
  private readonly HYPR_SCRIPTS = `${this.CONFIG_DIR}/hypr/hyprland/scripts`;
  private readonly CACHE_DIR = `${GLib.get_home_dir()}/.cache/lunar`;
  private readonly STATE_DIR = `${GLib.get_home_dir()}/.local/state/lunar`;
  
  private currentScheme: SchemeType = "scheme-tonal-spot";
  private currentMode: ColorMode = "dark";
  private currentWallpaper: string = "";

  async applyWallpaper(
    wallpaperPath: string, 
    scheme?: SchemeType,
    mode?: ColorMode
  ): Promise<ThemeApplicationResult> {
    try {
      const finalScheme = scheme || this.currentScheme;
      const finalMode = mode || this.currentMode;

      const setResult = await this.setWallpaper(wallpaperPath, finalScheme, finalMode);
      
      if (!setResult.success) {
        throw setResult.error || new Error("Failed to set wallpaper");
      }

      const themeResult = await this.generateTheme(wallpaperPath, finalScheme, finalMode);

      this.currentWallpaper = wallpaperPath;
      this.currentScheme = finalScheme;
      this.currentMode = finalMode;

      return {
        success: true,
        wallpaperPath,
        theme: themeResult,
      };

    } catch (error) {
      return {
        success: false,
        error: error as Error,
        wallpaperPath,
      };
    }
  }

  async switchScheme(scheme: SchemeType): Promise<ThemeApplicationResult> {
    if (!this.currentWallpaper) {
      return {
        success: false,
        error: new Error("No wallpaper currently set"),
        wallpaperPath: "",
      };
    }

    return this.applyWallpaper(this.currentWallpaper, scheme, this.currentMode);
  }

  async switchMode(mode: ColorMode): Promise<ThemeApplicationResult> {
    if (!this.currentWallpaper) {
      return {
        success: false,
        error: new Error("No wallpaper currently set"),
        wallpaperPath: "",
      };
    }

    return this.applyWallpaper(this.currentWallpaper, this.currentScheme, mode);
  }

  getCurrentScheme(): SchemeType {
    return this.currentScheme;
  }

  getCurrentMode(): ColorMode {
    return this.currentMode;
  }

  async loadSchemeMetadata(): Promise<SchemeMetadata | null> {
    try {
      const metadataPath = `${this.STATE_DIR}/active-scheme.json`;
      const content = await execAsync(`cat "${metadataPath}"`);
      const metadata = JSON.parse(content) as SchemeMetadata;
      
      this.currentScheme = metadata.scheme;
      this.currentMode = metadata.mode;
      this.currentWallpaper = metadata.wallpaper;
      
      return metadata;
    } catch {
      return null;
    }
  }

  private async setWallpaper(
    wallpaperPath: string, 
    scheme: SchemeType,
    mode: ColorMode
  ): Promise<WallpaperSetResult> {
    // Try wallpaper.sh script first
    try {
      await execAsync(
        `${this.HYPR_SCRIPTS}/wallpaper.sh set "${wallpaperPath}" wave 2 ${scheme} ${mode}`
      );
      return { success: true, method: "script" };
    } catch {}

    // Fallback to swww
    try {
      await execAsync([
        "swww", "img", wallpaperPath,
        "--transition-fps", "60",
        "--transition-type", "wipe",
        "--transition-duration", "1"
      ]);
      return { success: true, method: "swww" };
    } catch {}

    // Fallback to hyprpaper
    try {
      await execAsync(`hyprctl hyprpaper preload "${wallpaperPath}"`);
      await execAsync(`hyprctl hyprpaper wallpaper ",${wallpaperPath}"`);
      return { success: true, method: "hyprpaper" };
    } catch {
      return {
        success: false,
        error: new Error("No wallpaper setter available"),
      };
    }
  }

  private async generateTheme(
    wallpaperPath: string,
    scheme: SchemeType,
    mode: ColorMode
  ): Promise<ThemeProperties> {
    try {
      const matugen = GLib.find_program_in_path("matugen");
      if (!matugen) {
        throw new Error("matugen not found in PATH");
      }

      // FIXED: Use correct matugen flags (matches matshell)
      await execAsync(
        `${matugen} -t "${scheme}" -m "${mode}" image "${wallpaperPath}"`
      );

      await this.reloadStyles();
      await this.cacheSchemeMetadata({
        wallpaper: wallpaperPath,
        scheme,
        mode,
        generated_at: new Date().toISOString(),
      });

      return {
        tone: 50,
        chroma: 50,
        mode,
        scheme,
      };

    } catch (error) {
      throw error;
    }
  }

  private async cacheSchemeMetadata(metadata: SchemeMetadata): Promise<void> {
    try {
      await execAsync(`mkdir -p "${this.STATE_DIR}"`);
      const metadataPath = `${this.STATE_DIR}/active-scheme.json`;
      const content = JSON.stringify(metadata, null, 2);
      await execAsync(`echo '${content}' > "${metadataPath}"`);
    } catch (error) {
      // Non-critical, just log
      console.warn("Failed to cache scheme metadata:", error);
    }
  }

  private async reloadStyles(): Promise<void> {
    try {
      const scssPath = `${this.CONFIG_DIR}/ags/src/style/index.scss`;
      const cssPath = `${this.CONFIG_DIR}/ags/src/style/styles.css`;

      await execAsync(`sass "${scssPath}" "${cssPath}"`);
    } catch (error) {
      console.warn("Style reload failed:", error);
    }
  }

  async setRandomWallpaper(scheme?: SchemeType, mode?: ColorMode): Promise<void> {
    try {
      const finalScheme = scheme || this.currentScheme;
      const finalMode = mode || this.currentMode;
      await execAsync(`${this.HYPR_SCRIPTS}/wallpaper.sh random ${finalScheme} ${finalMode}`);
    } catch (error) {
      throw error;
    }
  }

  async cycleWallpaper(scheme?: SchemeType, mode?: ColorMode): Promise<void> {
    try {
      const finalScheme = scheme || this.currentScheme;
      const finalMode = mode || this.currentMode;
      await execAsync(`${this.HYPR_SCRIPTS}/wallpaper.sh cycle ${finalScheme} ${finalMode}`);
    } catch (error) {
      throw error;
    }
  }
}