import { Astal, Gtk, Gdk } from "ags/gtk4";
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
      cssClasses={["system-menu-window"]}
      application={app}
      anchor={TOP | RIGHT}      
      keymode={Astal.Keymode.ON_DEMAND}
      exclusivity={Astal.Exclusivity.IGNORE}
      layer={Astal.Layer.OVERLAY}
      visible={false}
      $={(self) => {
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_, keyval) => {
          if (keyval === Gdk.KEY_Escape) {
            self.hide();
            return true;
          }
          return false;
        });
        self.add_controller(keyController);

        // const focusController = new Gtk.EventControllerFocus();
        // focusController.connect("leave", () => {
        //   self.hide();
        // });
        // self.add_controller(focusController);
      }}
    >
      <overlay>


        {/* 3. MENU CONTENT: Positioned with margins */}
        <box
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          marginTop={55} 
          cssClasses={["system-menu"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={8}
        >
          <Toggles />
          <Sliders />
          <BatteryBox />
        </box>
      </overlay>
    </window>
  );
}

export function toggleSystemMenu() {
  const win = app.get_window("system-menu");
  if (win) {
    if (win.visible) {
      win.hide();
    } else {
      win.set_visible(true);
      win.present(); 
    }
  }
}
