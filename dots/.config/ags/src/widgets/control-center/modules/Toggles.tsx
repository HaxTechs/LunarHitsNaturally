import { Gtk } from "ags/gtk4";
import Bluetooth from "gi://AstalBluetooth";
import Network from "gi://AstalNetwork";
import { WiFiBox } from "./wifi/WiFiBox";
import { BluetoothBox } from "./bluetooth/BluetoothBox";

export function Toggles() {
  const bluetooth = Bluetooth.get_default();
  const network = Network.get_default();

  return (
    <box cssClasses={["toggles"]} orientation={Gtk.Orientation.VERTICAL} spacing={6}>
      {/* WiFi Box - Expandable */}
      {network?.wifi && <WiFiBox />}

      {/* Bluetooth Box - Expandable */}
      {bluetooth.adapter && <BluetoothBox />}
    </box>
  );
}