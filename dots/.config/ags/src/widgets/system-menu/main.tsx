import { Astal, Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { Sliders } from "./modules/Sliders";
import { Toggles } from "./modules/Toggles";
import { BatteryBox } from "./modules/BatteryBox";

export default function SystemMenu() {
  console.log("🏗️  SystemMenu: Initializing...");
  
  const { TOP, RIGHT } = Astal.WindowAnchor;

  return (
    <window
      name="system-menu"
      namespace="system-menu"
      application={app}
      layer={Astal.Layer.OVERLAY}
      anchor={TOP | RIGHT}
      keymode={Astal.Keymode.ON_DEMAND}
      exclusivity={Astal.Exclusivity.IGNORE}
      visible={false}
      cssClasses={["system-menu-window"]}
      $={(self) => {
        console.log("✅ SystemMenu window created:", self.name);
        console.log("📍 Window anchor:", self.anchor);
        console.log("🎨 Window layer:", self.layer);
      }}
    >
      <box
        cssClasses={["system-menu"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={8}
      >
        <Toggles />
        <Sliders />
        <BatteryBox />
      </box>
    </window>
  );
}

export function toggleSystemMenu() {
  const win = app.get_window("system-menu");
  if (win) {
    win.set_visible(!win.get_visible());
  }
}