import { Gtk } from "ags/gtk4";
import Bluetooth from "gi://AstalBluetooth";
import Network from "gi://AstalNetwork";
import Notifd from "gi://AstalNotifd";
import PowerProfiles from "gi://AstalPowerProfiles";
import { WiFiBox } from "./wifi/WiFiBox";
import { BluetoothBox } from "./bluetooth/BluetoothBox";
import { DndToggle } from "./DndToggle";
import { NightLightToggle } from "./nightLightToggle";
import { CaffeineToggle } from "./CaffeineToggle";
import { PowerModeToggle } from "./PowerModeToggle";

export function Toggles() {
  const bluetooth = Bluetooth.get_default();
  const network = Network.get_default();
  const notifd = Notifd.get_default();
  const powerProfiles = PowerProfiles.get_default();

  return (
    <box cssClasses={["toggles"]} orientation={Gtk.Orientation.VERTICAL} spacing={6}>
      {/* WiFi Box - Expandable */}
      {network?.wifi && <WiFiBox />}

      {/* Bluetooth Box - Expandable */}
      {bluetooth.adapter && <BluetoothBox />}

      {/* Quick Toggles Row */}
      <box cssClasses={["quick-toggles"]} spacing={6}>
        {/* DND Toggle */}
        {notifd && <DndToggle />}

        {/* Night Light Toggle */}
        <NightLightToggle />

        {/* Caffeine Toggle */}
        <CaffeineToggle />

        {/* Power Mode Toggle */}
        {powerProfiles && <PowerModeToggle />}
      </box>
    </box>
  );
}