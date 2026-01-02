import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { onCleanup } from "ags";
import Bluetooth from "gi://AstalBluetooth";
import { BluetoothDevices } from "./BluetoothDevices";

export function BluetoothPopup() {
  const bluetooth = Bluetooth.get_default();

  return (
    <window
      name="bluetooth-popup"
      namespace="bluetooth-popup"
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.NORMAL}
      keymode={Astal.Keymode.ON_DEMAND}
      visible={false}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.RIGHT
      }
      application={app}
      $={(self: Astal.Window) => {
        // Keyboard handler for ESC
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_ctrl, keyval) => {
          if (keyval === Gdk.KEY_Escape) {
            self.set_visible(false);
            return true;
          }
          return false;
        });

        self.add_controller(keyController);
      }}
    >
      {/* Backdrop for click-outside-to-close */}
      <box
        hexpand
        vexpand
        $={() => {
          const win = app.get_window("bluetooth-popup");
          if (win) win.set_visible(false);
          return false;
        }}
      >
        <box hexpand vexpand>
          <box hexpand />
          
          {/* Popup container positioned top-right */}
          <box
            cssClasses={["bluetooth-popup-window"]}
            valign={Gtk.Align.START}
            halign={Gtk.Align.END}
          >
            <box
              $={() => true}
            >
              <BluetoothDevices />
            </box>
          </box>
        </box>
      </box>
    </window>
  );
}