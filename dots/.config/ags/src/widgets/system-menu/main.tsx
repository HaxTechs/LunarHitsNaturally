import { Astal, Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { Sliders } from "./modules/Sliders";
import { Toggles } from "./modules/Toggles";
import { BatteryBox } from "./modules/BatteryBox";

export default function SystemMenu() {
  
  const { TOP, RIGHT } = Astal.WindowAnchor;

  return (
    <window
      name="system-menu"
      namespace="system-menu"
      application={app}
      anchor={TOP | RIGHT}
      keymode={Astal.Keymode.ON_DEMAND}
      exclusivity={Astal.Exclusivity.IGNORE}
      cssClasses={["system-menu-window"]}
      $={(self) => {
        self.set_visible(false);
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