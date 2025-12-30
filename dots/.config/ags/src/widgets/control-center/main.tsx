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
      cssClasses={["system-menu-window"]}
      $={(self: Astal.Window) => {
        // Set window initially hidden
        self.set_visible(false);

        // Add keyboard event controller for Escape key
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_ctrl: Gtk.EventControllerKey, keyval: number) => {
          if (keyval === Gdk.KEY_Escape) {
            self.set_visible(false);
            return true;
          }
          return false;
        });
        self.add_controller(keyController);

        // Add click controller on the window itself for outside clicks
        const windowClickController = new Gtk.GestureClick();
        windowClickController.connect("pressed", (_gesture: Gtk.GestureClick, _nPress: number, x: number, y: number) => {
          // Get the menu box (the actual visible menu content)
          const overlay = self.get_child() as Gtk.Overlay;
          if (!overlay) return;
          
          // Get the menu content box (second child of overlay)
          const menuBox = overlay.get_child() as Gtk.Box;
          if (!menuBox) return;

          // Get the allocation (position and size) of the menu box
          const allocation = menuBox.get_allocation();
          
          // Check if click is outside the menu box bounds
          const isOutside = (
            x < allocation.x ||
            x > allocation.x + allocation.width ||
            y < allocation.y ||
            y > allocation.y + allocation.height
          );

          if (isOutside) {
            self.set_visible(false);
          }
        });
        self.add_controller(windowClickController);
      }}
    >
      <overlay>
        {/* Invisible full-screen overlay to fill window space */}
        <box
          hexpand
          vexpand
          cssClasses={["system-menu-overlay"]}
        />

        {/* Actual menu content as overlay child */}
        <box
          cssClasses={["system-menu"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={8}
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          $={(self: Gtk.Box) => {
            // Stop click propagation on the menu itself
            const clickController = new Gtk.GestureClick();
            clickController.connect("pressed", () => {
              return true; 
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