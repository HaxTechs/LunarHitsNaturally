import app from "ags/gtk4/app";
import GLib from "gi://GLib";
import { exec } from "ags/process";
import { monitorFile } from "ags/file";

import { Bar, WallpaperPicker } from "./src/widgets";
import { getWallpaperCoordinator } from "./src/services/wallpaper";

// SCSS → CSS paths inside ~/.config/ags/
const configDir = GLib.get_user_config_dir();
const scss = `${configDir}/ags/src/style/index.scss`;
const css = `${configDir}/ags/src/style/styles.css`;

// -----------------------------------------------
// Live SCSS Compiler
// -----------------------------------------------
function compileCss() {
  try {
    exec(`sass ${scss} ${css}`);
    app.apply_css(css);
    console.log("🎨 CSS updated");
  } catch (err) {
    console.error("❌ CSS compile failed:", err);
  }
}

// -----------------------------------------------
// Handle commands from outside (ags request)
// -----------------------------------------------
function requestHandler(argv: string[], res: (msg: string) => void) {
  const cmd = argv[0];
  const picker = getWallpaperCoordinator();

  switch (cmd) {
    case "picker":
    case "wallpaper-picker":
      picker.toggle();
      res("Wallpaper picker toggled");
      break;

    case "random":
    case "wallpaper-random":
      picker.setRandomWallpaper().then(() => res("Random wallpaper set"));
      break;

    case "reload-css":
      compileCss();
      res("CSS reloaded");
      break;

    default:
      res(`Unknown command: ${cmd}`);
  }
}

// -----------------------------------------------
// Main Init
// -----------------------------------------------
function main() {
  console.log("🌙 Lunar starting...");

  // Initial CSS compilation
  compileCss();

  // Watch folders that contain SCSS
  const styleDirs = ["abstracts", "base", "components", "layouts", "material"];

  for (const dir of styleDirs) {
    monitorFile(`${configDir}/ags/src/style/${dir}`, compileCss);
  }

  // Also watch index.scss itself
  monitorFile(scss, compileCss);

  // Initialize widgets
  const monitors = app.get_monitors();
  monitors.forEach((m, i) => {
    try {
      Bar(m);
      console.log(`📌 Bar created on monitor ${i}`);
    } catch (err) {
      console.error(`Bar failed on monitor ${i}:`, err);
    }
  });

  // Register wallpaper picker window (hidden until needed)
  WallpaperPicker();
  console.log("🖼 Wallpaper picker ready");

  console.log("✨ Lunar started successfully!");
}

// -----------------------------------------------
// Start AGS App
// -----------------------------------------------
app.start({
  instanceName: "lunar",
  css,
  requestHandler,
  main,
});
