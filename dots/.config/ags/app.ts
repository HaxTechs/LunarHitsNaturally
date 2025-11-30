import app from "ags/gtk4/app";
import style from "./src/style/styles.scss";
import Bar from "./src/widgets/bar/Bar";

app.start({
  instanceName: "lunar",
  css: style,

  requestHandler(argv: string[], res: (response: any) => void) {
    console.log(`[Lunar] Request:`, argv);
    res("ok");
  },

  main() {
    console.log("🌙 Lunar starting...");

    const monitors = app.get_monitors();
    console.log(`📺 Found ${monitors.length} monitor(s)`);

    monitors.forEach((gdkmonitor, index) => {
      try {
        Bar(gdkmonitor);
        console.log(`✅ Bar initialized on monitor ${index}`);
      } catch (error) {
        console.error(`❌ Failed on monitor ${index}:`, error);
      }
    });

    console.log("✅ Lunar started successfully!");
  },
});
