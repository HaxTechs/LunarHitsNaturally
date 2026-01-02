import { Astal, Gtk, Gdk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { NotificationContent } from "./modules/NotificationContent";

export default function NotificationPanel() {
  const { TOP, RIGHT } = Astal.WindowAnchor;

  return (
    <window
      name="notification-panel"
      namespace="notification-panel"
      cssClasses={["notification-panel-window"]}
      application={app}
      anchor={TOP | RIGHT}
      keymode={Astal.Keymode.ON_DEMAND}
      exclusivity={Astal.Exclusivity.IGNORE}
      layer={Astal.Layer.OVERLAY}
      visible={false}
      $={(self) => {
        // ESC key to close
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_, keyval) => {
          if (keyval === Gdk.KEY_Escape) {
            self.hide();
            return true;
          }
          return false;
        });
        self.add_controller(keyController);
      }}
    >
      <overlay>
        {/* BACKDROP - Click outside to close */}
        <button
          cssClasses={["notification-panel-backdrop"]}
          hexpand
          vexpand
          onClicked={() => {
            app.get_window("notification-panel")?.hide();
          }}
        />

        {/* PANEL CONTENT - Positioned below system menu */}
        <box
          $type="overlay"
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          marginTop={75} // Position below system menu (55 + 20 spacing)
          cssClasses={["notification-panel"]}
          orientation={Gtk.Orientation.VERTICAL}
          $={(self) => {
            // Stop click propagation to backdrop
            const stopPropagation = new Gtk.GestureClick();
            stopPropagation.set_propagation_phase(Gtk.PropagationPhase.CAPTURE);
            stopPropagation.connect("pressed", () => {
              // Event consumed here, won't bubble to backdrop
            });
            self.add_controller(stopPropagation);
          }}
        >
          <NotificationContent />
        </box>
      </overlay>
    </window>
  );
}

export function toggleNotificationPanel() {
  const win = app.get_window("notification-panel");
  
  // Close system menu if open
  const systemMenu = app.get_window("system-menu");
  if (systemMenu?.visible) {
    systemMenu.hide();
  }

  if (win) {
    if (win.visible) {
      win.hide();
    } else {
      win.set_visible(true);
      win.present();
    }
  }
}