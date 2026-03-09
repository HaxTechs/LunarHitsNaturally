import { Gtk } from "ags/gtk4";
import { createState, onCleanup } from "ags";
import { exec, execAsync } from "ags/process";
import GLib from "gi://GLib";
import { Icon } from "../../../global/components/Icon";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";

const ICON_PATH = "src/global/assets/svg/Qs";
const light_svg = `${ICON_PATH}/light_mode.svg`;
const dark_svg = `${ICON_PATH}/dark_mode.svg`;

// Config file path
const CONFIG_DIR = `${GLib.get_user_config_dir()}/lunar`;
const THEME_CONFIG = `${CONFIG_DIR}/theme-mode.json`;

// Matugen config path
const MATUGEN_CONFIG = `${GLib.get_user_config_dir()}/matugen/config.toml`;

interface ThemeModeConfig {
  mode: "light" | "dark";
  lastWallpaper?: string;
}

export function ThemeModeToggle() {
  const HINT = "Theme Mode";
  // Load saved theme mode
  const loadThemeMode = (): "light" | "dark" => {
    try {
      if (GLib.file_test(THEME_CONFIG, GLib.FileTest.EXISTS)) {
        const [, contents] = GLib.file_get_contents(THEME_CONFIG);
        const config: ThemeModeConfig = JSON.parse(
          new TextDecoder().decode(contents)
        );
        return config.mode || "dark";
      }
    } catch (err) {
      console.error("Failed to load theme mode:", err);
    }
    return "dark"; // Default to dark
  };

  // Save theme mode
  const saveThemeMode = (mode: "light" | "dark", wallpaper?: string) => {
    try {
      if (!GLib.file_test(CONFIG_DIR, GLib.FileTest.EXISTS)) {
        GLib.mkdir_with_parents(CONFIG_DIR, 0o755);
      }

      const config: ThemeModeConfig = {
        mode,
        lastWallpaper: wallpaper,
      };

      GLib.file_set_contents(THEME_CONFIG, JSON.stringify(config, null, 2));
    } catch (err) {
      console.error("Failed to save theme mode:", err);
    }
  };

  // Get current wallpaper
  const getCurrentWallpaper = (): string | null => {
    try {
      // Try to get from swww first
      const result = exec("swww query");
      const match = result.match(/image: (.+)/);
      if (match) return match[1];

      // Fallback: try hyprpaper
      const hyprpaperConfig = `${GLib.get_user_config_dir()}/hypr/hyprpaper.conf`;
      if (GLib.file_test(hyprpaperConfig, GLib.FileTest.EXISTS)) {
        const [, contents] = GLib.file_get_contents(hyprpaperConfig);
        const config = new TextDecoder().decode(contents);
        const preloadMatch = config.match(/preload\s*=\s*(.+)/);
        if (preloadMatch) return preloadMatch[1].trim();
      }
    } catch (err) {
      console.warn("Could not get current wallpaper:", err);
    }
    return null;
  };

  // Apply theme mode using matugen
  const applyThemeMode = async (mode: "light" | "dark") => {
    const wallpaper = getCurrentWallpaper();

    if (!wallpaper) {
      console.error("No wallpaper found, cannot apply theme");
      return false;
    }

    try {
      console.log(`Applying ${mode} mode with wallpaper: ${wallpaper}`);

      // Run matugen with the specified mode
      await execAsync([
        "bash",
        "-c",
        `matugen image "${wallpaper}" -m "${mode}"`
      ]);

      // Save the mode
      saveThemeMode(mode, wallpaper);

      return true;
    } catch (err) {
      console.error("Failed to apply theme mode:", err);
      return false;
    }
  };

  const [isDarkMode, setIsDarkMode] = createState(loadThemeMode() === "dark");
  const [isToggling, setIsToggling] = createState(false);

  const toggle = async () => {
    if (isToggling.peek()) {
      console.log("Theme: Already toggling, ignoring click");
      return;
    }

    setIsToggling(true);
    const currentMode = isDarkMode.peek();
    const newMode = currentMode ? "light" : "dark";

    // Optimistic UI update
    setIsDarkMode(!currentMode);

    const success = await applyThemeMode(newMode);

    if (!success) {
      // Revert on failure
      setIsDarkMode(currentMode);
      console.error("Theme: Failed to apply mode");
    } else {
      console.log(`Theme: Switched to ${newMode} mode`);
    }

    setIsToggling(false);
  };

  // Cleanup
  onCleanup(() => {
    const mode = isDarkMode.peek() ? "dark" : "light";
    saveThemeMode(mode);
  });

  return (
    <button
      cssClasses={isDarkMode.as(
        (dark) => dark ? ["quick-toggle"] : ["quick-toggle", "active"]
      )}
      onClicked={toggle}
      sensitive={isToggling.as((toggling) => !toggling)}
      tooltipText={isDarkMode.as(
        (dark) => dark
          ? "Switch to Light Mode\nClick to use light theme colors"
          : "Switch to Dark Mode\nClick to use dark theme colors"
      )}
    >
      <Gtk.EventControllerMotion
        onEnter={() => setActionHoverHint(HINT)}
        onLeave={() => clearActionHoverHint(HINT)}
      />
      <box
        halign={Gtk.Align.CENTER}
        valign={Gtk.Align.CENTER}
      >
        <image
          iconName={isDarkMode.as((dark) => dark ? "dark-mode-symbolic" : "light-mode-symbolic")}
          pixelSize={24}
          cssClasses={["toggle-icon"]}
        />
      </box>
    </button>
  );
}
