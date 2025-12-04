import app from "ags/gtk4/app";
import { exec, execAsync } from "ags/process";
import { monitorFile } from "ags/file";
import GLib from "gi://GLib";
import { getWallpaperCoordinator } from "./src/services/wallpaper";
import style from "./src/style/index.scss";

// Widgets
import { Bar, WallpaperPicker } from "./src/widgets";

// Style paths
const configDir = GLib.get_user_config_dir();
const scss = `${configDir}/ags/src/style/index.scss`;
const css = `${configDir}/ags/src/style/styles.css`;

/**
 * Reload CSS when SCSS changes
 */
function reloadCss() {
  console.log("🎨 SCSS change detected - recompiling...");
  try {
    exec(`sass ${scss} ${css}`);
    app.apply_css(css);
    console.log("✅ CSS reloaded");
  } catch (error) {
    console.error("❌ CSS compilation failed:", error);
  }
}

/**
 * Main application entry
 */
app.start({
  css,
  instanceName: "lunar",

  /**
   * Request handler for external commands
   * Usage: ags request <command>
   */
  requestHandler(argv: string[], res: (response: any) => void) {
    const command = argv[0];
    console.log(`[Lunar] Request: ${command}`);

    const coordinator = getWallpaperCoordinator();

    switch (command) {
      case "wallpaper-picker":
      case "picker":
        coordinator.toggle();
        res("Wallpaper picker toggled");
        break;

      case "wallpaper-random":
      case "random":
        coordinator.setRandomWallpaper().then(() => {
          res("Random wallpaper set");
        });
        break;

      case "wallpaper-refresh":
      case "refresh":
        coordinator.refresh().then(() => {
          res("Wallpapers refreshed");
        });
        break;

      case "reload-css":
        reloadCss();
        res("CSS reloaded");
        break;

      default:
        res(`Unknown command: ${command}`);
    }
  },

  /**
   * Main initialization
   */
  main() {
    console.log("🌙 Lunar starting with matugen integration...");

    // Compile initial CSS
    try {
      exec(`sass ${scss} ${css}`);
      console.log("✅ Initial CSS compiled");
    } catch (error) {
      console.error("❌ Initial CSS compilation failed:", error);
    }

    // Watch SCSS files for changes
    const styleDirectories = [
      "abstracts",
      "base", 
      "components",
      "layouts",
      "material"
    ];

    styleDirectories.forEach((dir) => {
      try {
        monitorFile(`${configDir}/ags/src/style/${dir}`, reloadCss);
      } catch (error) {
        console.warn(`Failed to watch ${dir}:`, error);
      }
    });

    // Also watch the main styles.scss
    try {
      monitorFile(`${configDir}/ags/src/style/styles.scss`, reloadCss);
    } catch (error) {
      console.warn("Failed to watch styles.scss:", error);
    }

    // Initialize wallpaper coordinator
    const coordinator = getWallpaperCoordinator();
    console.log("⌨️ Wallpaper picker initialized");
    console.log("📋 Available commands:");
    console.log("  - picker: Toggle wallpaper picker");
    console.log("  - random: Set random wallpaper");
    console.log("  - refresh: Refresh wallpaper list");
    console.log("  - reload-css: Reload styles");

    // Initialize widgets
    const monitors = app.get_monitors();
    console.log(`📺 Found ${monitors.length} monitor(s)`);

    monitors.forEach((monitor, index) => {
      try {
        Bar(monitor);
        console.log(`✅ Bar initialized on monitor ${index}`);
      } catch (error) {
        console.error(`❌ Failed to initialize bar on monitor ${index}:`, error);
      }
    });

    // Register wallpaper picker (always available, visibility controlled by coordinator)
    WallpaperPicker();
    console.log("✅ Wallpaper picker registered");

    console.log("✅ Lunar started successfully!");
  },
});

// import app from "ags/gtk4/app";
// import style from "./src/style/styles.scss";
// import Bar from "./src/widgets/bar/Bar";
// import { WallpaperChooserManager } from "./src/utils/wallpaper/WallChooserManager";

// // Import matugen system
// import { WallpaperStore } from "./src/utils/wallpaper/wallStore";
// import { StyleReloader } from "./src/utils/style/StyleReloader";

// app.start({
//   instanceName: "lunar",
//   css: style,

//   requestHandler(argv: string[], res: (response: any) => void) {
//     console.log(`[Lunar] Request:`, argv);
    
//     // Handle wallpaper commands
//     if (argv[0]?.startsWith("wallpaper")) {
//       manager.handleKeybind(argv[0]).then(result => res(result));
//       return;
//     }
    
//     res("ok");
//   },

//   main() {
//     console.log("🌙 Lunar starting with matugen integration...");

//     // Initialize wallpaper system
//     const manager = WallpaperChooserManager.getInstance();
//     manager.initializeKeybinds();
    
//     // Optional: Listen to wallpaper changes
//     manager.onWallpaperSelected((wallpaper) => {
//       console.log(`🌙 Wallpaper changed to: ${wallpaper.name}`);
//     });
    

//     // Initialize matugen color system
//     initializeMatugenSystem();

//     const monitors = app.get_monitors();
//     console.log(`📺 Found ${monitors.length} monitor(s)`);

//     monitors.forEach((gdkmonitor, index) => {
//       try {
//         Bar(gdkmonitor);
//         console.log(`✅ Bar initialized on monitor ${index}`);
//       } catch (error) {
//         console.error(`❌ Failed on monitor ${index}:`, error);
//       }
//     });

//     console.log("✅ Lunar started successfully with dynamic theming!");
//   },
// });

// /**
//  * Initialize the matugen wallpaper-driven color system
//  */
// async function initializeMatugenSystem(): Promise<void> {
//   try {
//     console.log("🎨 Initializing matugen wallpaper-driven theming system...");

//     // Initialize wallpaper store
//     const wallpaperStore = new WallpaperStore();
    
//     // Initialize style reloader for CSS hot reload
//     const styleReloader = new StyleReloader();
//     await styleReloader.initialize();

//     // Detect current wallpaper and apply theme
//     await detectAndApplyWallpaperTheme(wallpaperStore);

//     // Setup wallpaper monitoring
//     setupWallpaperMonitoring(wallpaperStore);

//     // Manual commands for theme control
//     setupThemeCommands(wallpaperStore);

//     console.log("✅ Matugen system initialized successfully");

//   } catch (error) {
//     console.error("❌ Failed to initialize matugen system:", error);
//     console.log("📝 Lunar will continue with fallback colors");
//   }
// }

// /**
//  * Detect current wallpaper and apply theme
//  */
// async function detectAndApplyWallpaperTheme(wallpaperStore: WallpaperStore): Promise<void> {
//   try {
//     // Try to find current wallpaper from common locations
//     const wallpaperPaths = [
//       `${GLib.get_home_dir()}/.config/hypr/wallpaper.png`,
//       `${GLib.get_home_dir()}/.config/swww/wallpaper.png`,
//       `${GLib.get_home_dir()}/Pictures/wallpaper.png`,
//       `${GLib.get_home_dir()}/.local/share/wallpapers/default.jpg`
//     ];

//     for (const path of wallpaperPaths) {
//       try {
//         // Check if file exists using test command
//         const { execAsync } = await import("ags/process");
//         await execAsync(`test -f "${path}" && echo "exists" || echo "notexists"`);
//         console.log(`🖼️ Found wallpaper at: ${path}`);
//         await wallpaperStore.setWallpaper(path);
//         return;
//       } catch (error) {
//         // Continue to next path
//       }
//     }

//     console.log("📝 No wallpaper found, using default theme");

//   } catch (error) {
//     console.warn("Wallpaper detection failed:", error);
//   }
// }

// /**
//  * Setup wallpaper change monitoring
//  */
// function setupWallpaperMonitoring(wallpaperStore: WallpaperStore): void {
//   try {
//     // Setup Hyprland wallpaper listener
//     wallpaperStore.setupHyprlandListener();

//     // Monitor for wallpaper changes periodically
//     setInterval(async () => {
//       try {
//         await wallpaperStore.refreshTheme();
//       } catch (error) {
//         console.warn("Theme refresh failed:", error);
//       }
//     }, 30000); // Check every 30 seconds

//     console.log("👂 Wallpaper monitoring initialized");

//   } catch (error) {
//     console.warn("Failed to setup wallpaper monitoring:", error);
//   }
// }

// /**
//  * Setup manual theme control commands
//  */
// function setupThemeCommands(wallpaperStore: WallpaperStore): void {
//   try {
//     // Manual theme mode commands
//     const commands = {
//       'theme-light': () => wallpaperStore.setManualMode('light'),
//       'theme-dark': () => wallpaperStore.setManualMode('dark'),
//       'theme-refresh': () => wallpaperStore.refreshTheme(),
//       'theme-vibrant': () => wallpaperStore.setManualScheme('scheme-vibrant'),
//       'theme-neutral': () => wallpaperStore.setManualScheme('scheme-neutral'),
//     };

//     // These can be triggered via the request handler
//     console.log("🎛️ Theme control commands ready");
//     console.log("Use: theme-light, theme-dark, theme-refresh, theme-vibrant, theme-neutral");

//   } catch (error) {
//     console.warn("Failed to setup theme commands:", error);
//   }
// }

// // Add GLib import for file operations
// import GLib from "gi://GLib";
