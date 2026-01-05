import app from "ags/gtk4/app";
import GLib from "gi://GLib";
import { exec } from "ags/process";
import { monitorFile } from "ags/file";
import {
  Bar,
  CommandCenter, 
  SystemMenu, 
  NotificationPanel,    
  NotificationPopups,   
} 
from "./src/widgets";
import { getWallpaperCoordinator } from "./src/services/wallpaper";
import { getClipboardCoordinator } from "./src/services/clipboard";
import { restoreToggleStates } from "./src/utils/toggleUtils";
import { WiFiPopup } from "./src/widgets/control-center/modules/wifi/WiFiPop";
import { BluetoothPopup } from "./src/widgets/control-center/modules/bluetooth/BluePop";
import MusicPlayer from "./src/widgets/media/main";

// Paths (inside ~/.config/ags/)
const configDir = GLib.get_user_config_dir();
const scss = `${configDir}/ags/src/style/index.scss`;
const css = `${configDir}/ags/src/style/styles.css`;


function compileCss() {
  try {
    exec(`sass ${scss} ${css}`);
    app.apply_css(css);
    console.log("[CSS] Compiled & applied");
  } catch (err) {
    console.error("[CSS] Compilation failed:", err);
  }
}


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

      case "clipboard-items":
        getClipboardCoordinator();
        respond("Clipboard items loaded");
        break;

    default:
      respond(`Unknown command: ${cmd}`);
  }
}

function main() {
  compileCss();

  const styleDirs = ["abstracts", "base", "components", "layouts", "material"];

  for (const dir of styleDirs) {
    monitorFile(`${configDir}/ags/src/style/${dir}`, compileCss);
  }

  monitorFile(scss, compileCss);

  const monitors = app.get_monitors();
  monitors.forEach((monitor, i) => {
    try {
      Bar(monitor);
      console.log(`[UI] Bar initialized on monitor ${i}`);
      MusicPlayer(monitor);
      console.log(`[UI] Music Player initialized on monitor ${i}`);
    } catch (err) {
      console.error(`[UI] Failed to load Bar on monitor ${i}:`, err);
    }
  });

  CommandCenter();
  SystemMenu();
  WiFiPopup();
  BluetoothPopup();
  NotificationPanel();
  NotificationPopups();
  console.log("[UI] Notification system initialized");


  setTimeout(() => {
    restoreToggleStates();
    const coordinator = getWallpaperCoordinator();
  }, 1000);

}

app.start({
  instanceName: "lunar",
  css,
  main,
  requestHandler,
});
