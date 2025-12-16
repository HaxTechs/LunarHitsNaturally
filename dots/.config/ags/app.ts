import app from "ags/gtk4/app";
import GLib from "gi://GLib";
import { exec } from "ags/process";
import { monitorFile } from "ags/file";

import { Bar, CommandCenter } from "./src/widgets";
import { getWallpaperCoordinator } from "./src/services/wallpaper";

// Paths (inside ~/.config/ags/)
const configDir = GLib.get_user_config_dir();
const scss = `${configDir}/ags/src/style/index.scss`;
const css = `${configDir}/ags/src/style/styles.css`;

// -----------------------------------------------------------------------------
// SCSS → CSS compiler
// -----------------------------------------------------------------------------
function compileCss() {
  try {
    exec(`sass ${scss} ${css}`);
    app.apply_css(css);
    console.log("[CSS] Compiled & applied");
  } catch (err) {
    console.error("[CSS] Compilation failed:", err);
  }
}

// -----------------------------------------------------------------------------
// AGS request handler
// -----------------------------------------------------------------------------
function requestHandler(argv: string[], respond: (msg: string) => void) {
  const cmd = argv[0];

  switch (cmd) {
    case "reload-css":
      compileCss();
      respond("CSS reloaded");
      break;

    case "command-center":
      CommandCenter();
      respond("Command Center launched");
      break;

    default:
      respond(`Unknown command: ${cmd}`);
  }
}

// -----------------------------------------------------------------------------
// Main init function
// -----------------------------------------------------------------------------
function main() {
  // Compile once on startup
  compileCss();

  // Watch SCSS folders for hot reload
  const styleDirs = ["abstracts", "base", "components", "layouts", "material"];

  for (const dir of styleDirs) {
    monitorFile(`${configDir}/ags/src/style/${dir}`, compileCss);
  }

  monitorFile(scss, compileCss);

  // Spawn Bar on every monitor
  const monitors = app.get_monitors();
  monitors.forEach((monitor, i) => {
    try {
      Bar(monitor);
      console.log(`[UI] Bar initialized on monitor ${i}`);
    } catch (err) {
      console.error(`[UI] Failed to load Bar on monitor ${i}:`, err);
    }
  });

  // Command Center 
  CommandCenter();

  setTimeout(() => {
    const coordinator = getWallpaperCoordinator();
  }, 1000);

}

// -----------------------------------------------------------------------------
// Start AGS app
// -----------------------------------------------------------------------------
app.start({
  instanceName: "lunar",
  css,
  main,
  requestHandler,
});
