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
      application={app}
      anchor={TOP | RIGHT}
      keymode={Astal.Keymode.ON_DEMAND}
      exclusivity={Astal.Exclusivity.IGNORE}
      marginTop={42}
      marginRight={12}
      cssClasses={["system-menu-window"]}
      $={(self: Astal.Window) => {
        self.set_visible(false);

        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_ctrl: Gtk.EventControllerKey, keyval: number) => {
          if (keyval === Gdk.KEY_Escape) {
            self.set_visible(false);
            return true;
          }
          return false;
        });
        self.add_controller(keyController);
      }}
    >
      <overlay>
        {/* Invisible full-screen overlay to catch outside clicks */}
        <box
          hexpand
          vexpand
          $={(self: Gtk.Box) => {
            const clickController = new Gtk.GestureClick();
            clickController.connect("pressed", () => {
              const win = app.get_window("system-menu");
              if (win) {
                win.set_visible(false);
              }
            });
            self.add_controller(clickController);
          }}
        />

        {/* Actual menu content as overlay child */}
        <box
          cssClasses={["system-menu"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={8}
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          $={(self: Gtk.Box) => {
            const clickController = new Gtk.GestureClick();
            clickController.connect("pressed", () => {
              return true; // Consume the event, don't propagate to overlay
            });
            self.add_controller(clickController);
          }}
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
    const isVisible = win.get_visible();
    win.set_visible(!isVisible);
    
    if (!isVisible) {
      win.present();
    }
  } else {
    console.error("System menu window not found!");
  }
}