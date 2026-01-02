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
    <box 
      cssClasses={["toggles"]} 
      orientation={Gtk.Orientation.VERTICAL} 
      spacing={8}
    >
      {/* Row 1: WiFi and Bluetooth */}
      <box cssClasses={["expandable-row"]} spacing={8} >
        {network?.wifi && <WiFiBox />}
        {notifd && <DndToggle />}
        <NightLightToggle />
      </box>
      <box cssClasses={["expandable-row"]} spacing={8} >
        {bluetooth.adapter && <BluetoothBox />}
        <CaffeineToggle />
        {/* i want an empty toggle here*/}
      </box>

      {/* Row 2: Quick Toggles (DND, Night, Caffeine) */}
      <box cssClasses={["quick-toggles-row"]} spacing={8} >
        
      </box>

      {/* Row 3: Power Profile (Full Width, Separate) */}
      <box cssClasses={["power-row"]}>
        {powerProfiles && <PowerModeToggle />}
      </box>
    </box>
  );
}