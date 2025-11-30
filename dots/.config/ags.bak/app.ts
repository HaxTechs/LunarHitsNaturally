// app.ts - LunarHitsNaturally with Matshell Backend
// Main Entry Point

import app from "ags/gtk4/app";
import style from "./src/style/main.scss";
import { NotificationPopups } from "./src/widgets/notifications/index";

app.start({
  instanceName: "lunar",
  css: style,

  requestHandler(request: string, res: (response: any) => void) {
    // Handle IPC requests (for ags -r commands)
    console.log(`[Lunar] Request: ${request}`);
    res("ok");
  },

  main() {
    console.log("🌙 Lunar starting...");

    // Get monitors
    const monitors = app.get_monitors();
    console.log(`📺 Found ${monitors.length} monitor(s)`);

    // Create notification popups for each monitor
    monitors.forEach((gdkmonitor, index) => {
      try {
        NotificationPopups(gdkmonitor);
        console.log(`✅ Notifications initialized on monitor ${index}`);
      } catch (error) {
        console.error(`❌ Failed to initialize notifications on monitor ${index}:`, error);
      }
    });

    console.log("✅ Lunar started successfully!");
  },
});