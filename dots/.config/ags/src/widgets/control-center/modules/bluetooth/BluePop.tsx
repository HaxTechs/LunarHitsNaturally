import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import Bluetooth from "gi://AstalBluetooth";
import { BluetoothDevices } from "./BluetoothDevices";

export function BluetoothPopup() {
  const bluetooth = Bluetooth.get_default();

  return (
    <window
      name="bluetooth-popup"
      namespace="bluetooth-popup"
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.IGNORE}
      keymode={Astal.Keymode.ON_DEMAND}
      visible={false}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.BOTTOM |
        Astal.WindowAnchor.LEFT |
        Astal.WindowAnchor.RIGHT
      }
      application={app}
      $={(self) => {
        // ESC key handler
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
        {/* BASE LAYER */}
        <button
          cssClasses={["popup-backdrop"]}
          hexpand
          vexpand
          onClicked={() => {
            app.get_window("bluetooth-popup")?.hide();
          }}
        />

        {/* OVERLAY LAYER */}
        <box
          $type="overlay"
          cssClasses={["bluetooth-popup-window"]}
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          $={(self) => {
            const stopPropagation = new Gtk.GestureClick();
            
            stopPropagation.set_propagation_phase(Gtk.PropagationPhase.CAPTURE);
            
            stopPropagation.connect("pressed", () => {

            });
            
            self.add_controller(stopPropagation);
          }}
        >
          <BluetoothDevices />
        </box>
      </overlay>
    </window>
  );
}