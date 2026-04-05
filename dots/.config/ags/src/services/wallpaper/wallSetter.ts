import GLib from "gi://GLib";
import { Process, subprocess, execAsync } from "ags/process";
import type { WallpaperSetResult } from "./types";

interface WallpaperStrategy {
  readonly name: string;
  canSet(): Promise<boolean>;
  setWallpaper(imagePath: string, scheme?: string, mode?: string): Promise<WallpaperSetResult>;
  dispose?(): void;
}


class WallpaperScriptStrategy implements WallpaperStrategy {
  readonly name = "wallpaper.sh";
  private readonly HYPR_SCRIPTS = `${GLib.get_home_dir()}/.config/hypr/hyprland/scripts`;
  private readonly scriptPath = `${this.HYPR_SCRIPTS}/wallpaper.sh`;

  async canSet(): Promise<boolean> {
    // Check if script exists and is executable
    return GLib.file_test(this.scriptPath, GLib.FileTest.IS_EXECUTABLE);
  }

  async setWallpaper(
    imagePath: string,
    scheme: string = "scheme-tonal-spot",
    mode: string = "dark"
  ): Promise<WallpaperSetResult> {
    try {
      // Call wallpaper.sh with: set <image> <transition> <duration> <scheme> <mode>
      await execAsync(
        `${this.scriptPath} set "${imagePath}" wave 2 ${scheme} ${mode}`
      );

      console.log(`Wallpaper set via script: ${scheme} ${mode}`);
      return { success: true };
    } catch (error) {
      return {
        success: false,
        error: error instanceof Error ? error : new Error(String(error)),
      };
    }
  }
}

/**
 * AWWW (fallback)
 */
class AwwwStrategy implements WallpaperStrategy {
  readonly name = "awww";
  private daemon: Process | null = null;

  async canSet(): Promise<boolean> {
    return GLib.find_program_in_path("awww") !== null;
  }

  async setWallpaper(imagePath: string): Promise<WallpaperSetResult> {
    try {
      if (!(await this.isDaemonRunning())) {
        await this.startDaemon();
      }

      await execAsync([
        "awww",
        "img",
        imagePath,
        "--transition-type",
        "fade",
        "--transition-duration",
        "1",
        "--transition-fps",
        "60",
      ]);

      return { success: true };
    } catch (error) {
      return {
        success: false,
        error: error instanceof Error ? error : new Error(String(error)),
      };
    }
  }

  private async isDaemonRunning(): Promise<boolean> {
    try {
      await execAsync(["awww", "query"]);
      return true;
    } catch {
      return false;
    }
  }

  private async startDaemon(): Promise<void> {
    if (this.daemon) return;

    this.daemon = subprocess(
      ["awww-daemon"],
      (stdout: string) => {
        if (stdout.trim()) console.debug("awww-daemon:", stdout.trim());
      },
      (stderr: string) => {
        if (stderr.trim()) console.debug("awww-daemon:", stderr.trim());
      }
    );

    // Wait for daemon to be ready
    await new Promise((resolve) => setTimeout(resolve, 1000));
  }

  dispose(): void {
    if (this.daemon) {
      try {
        this.daemon.kill();
        console.log("awww daemon stopped");
      } catch (error) {
        console.error("Failed to stop awww daemon:", error);
      } finally {
        this.daemon = null;
      }
    }
  }
}

/**
 * Hyprpaper wallpaper setter strategy (fallback)
 */
class HyprpaperStrategy implements WallpaperStrategy {
  readonly name = "hyprpaper";

  async canSet(): Promise<boolean> {
    return GLib.find_program_in_path("hyprctl") !== null;
  }

  async setWallpaper(imagePath: string): Promise<WallpaperSetResult> {
    try {
      const hyprctl = GLib.find_program_in_path("hyprctl");
      if (!hyprctl) {
        return {
          success: false,
          error: new Error("hyprctl not found"),
        };
      }

      // Unload previous wallpapers
      try {
        await execAsync([hyprctl, "hyprpaper", "unload", "all"]);
      } catch {
        // Ignore errors - might not have any loaded
      }

      // Preload new wallpaper
      await execAsync([hyprctl, "hyprpaper", "preload", imagePath]);

      // Get monitors
      const monitorOutput = await execAsync([hyprctl, "monitors", "-j"]);
      const monitors = JSON.parse(monitorOutput);

      // Set wallpaper on all monitors
      await Promise.all(
        monitors.map((monitor: any) =>
          execAsync([hyprctl, "hyprpaper", "wallpaper", `${monitor.name},${imagePath}`])
        )
      );

      return { success: true };
    } catch (error) {
      return {
        success: false,
        error: error instanceof Error ? error : new Error(String(error)),
      };
    }
  }
}

/**
 * Priority: wallpaper.sh script > awww > hyprpaper
 */
export class WallpaperSetter {
  private strategies: WallpaperStrategy[];

  constructor() {
    this.strategies = [
      new WallpaperScriptStrategy(),
      new AwwwStrategy(),
      new HyprpaperStrategy(),
    ];
  }

  async setWallpaper(
    imagePath: string,
    scheme?: string,
    mode?: string
  ): Promise<WallpaperSetResult> {
    for (const strategy of this.strategies) {
      if (await strategy.canSet()) {
        const result = await strategy.setWallpaper(imagePath, scheme, mode);

        if (result.success) {
          console.log(`✅ Wallpaper set successfully with ${strategy.name}`);
          return result;
        }

        console.warn(`${strategy.name} failed:`, result.error?.message);
      }
    }

    return {
      success: false,
      error: new Error("No wallpaper setter available"),
    };
  }

  dispose(): void {
    this.strategies.forEach((strategy) => {
      strategy.dispose?.();
    });
  }
}
