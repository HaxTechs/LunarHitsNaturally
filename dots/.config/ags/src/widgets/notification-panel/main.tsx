import { Astal, Gtk, Gdk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { NotificationContent } from "./modules/NotificationContent";
import {
  clearNotificationPanelAppFilter,
  setNotificationPanelAppFilter,
} from "./state";

function closeNotificationPanel() {
  app.get_window("notification-panel")?.hide();
  clearNotificationPanelAppFilter();
}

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
            closeNotificationPanel();
            return true;
          }
          return false;
        });
        self.add_controller(keyController);
      }}
    >
      <overlay>
        {/* BACKDROP */}
        <button
          cssClasses={["notification-panel-backdrop"]}
          hexpand
          vexpand
          onClicked={closeNotificationPanel}
        />

        {/* PANEL CONTENT */}
        <box
          $type="overlay"
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          marginTop={43} 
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
  const systemMenu = app.get_window("system-menu");
  if (systemMenu?.visible) {
    systemMenu.hide();
  }

  const win = app.get_window("notification-panel");
  if (win) {
    if (win.visible) {
      closeNotificationPanel();
    } else {
      clearNotificationPanelAppFilter();
      win.set_visible(true);
      win.present();
    }
  }
}

export function openNotificationPanel(appName?: string) {
  const systemMenu = app.get_window("system-menu");
  if (systemMenu?.visible) {
    systemMenu.hide();
  }

  const win = app.get_window("notification-panel");
  if (!win) return;

  setNotificationPanelAppFilter(appName ?? null);
  win.set_visible(true);
  win.present();
}
