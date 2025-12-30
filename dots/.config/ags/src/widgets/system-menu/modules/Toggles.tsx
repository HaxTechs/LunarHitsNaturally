import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Bluetooth from "gi://AstalBluetooth";
import Network from "gi://AstalNetwork";
import { Icon } from "../../../global/components/Icon";
import { WiFiBox } from "./wifi/WiFiBox";

const ICON_PATH = "src/global/assets/svg/Qs";
const wifi_svg = `${ICON_PATH}/wifi.svg`;
const bluetooth_svg = `${ICON_PATH}/bluetooth.svg`;
const arrow_svg = `${ICON_PATH}/arrow.svg`;

export function Toggles() {
  const bluetooth = Bluetooth.get_default();
  const network = Network.get_default();
  const wifi = network.wifi;

  const getWifiLabel = () => {
    if (!wifi?.enabled) return "WiFi Off";
    if (wifi.ssid) return wifi.ssid;
    return "Not Connected";
  };

  const getBluetoothLabel = () => {
    if (!bluetooth.isPowered) return "Bluetooth Off";
    
    const connected = bluetooth.get_devices().filter(d => d.connected);
    if (connected.length > 0) {
      return connected.length === 1 
        ? connected[0].name || "Connected"
        : `${connected.length} Devices`;
    }
    
    return "Bluetooth";
  };

  return (
    <box cssClasses={["toggles"]} orientation={Gtk.Orientation.VERTICAL} spacing={6}>
      {/* WiFi Toggle */}
      {wifi && (
        <box cssClasses={["toggle-row", "wifi-toggle"]}>
          {network?.wifi && <WiFiBox />}
{/* 
          <button
            cssClasses={createBinding(wifi, "enabled").as(
              enabled => enabled ? ["toggle-button", "active"] : ["toggle-button"]
            )}
            onClicked={() => wifi.set_enabled(!wifi.enabled)}
            
          >
            <Icon icon={wifi_svg} size={20} cssClasses={["toggle-icon"]} />
           */}
          
          {/* <button
            cssClasses={["toggle-info"]}
            hexpand
            onClicked={() => {
              <WiFiBox />
              // TODO: Open WiFi networks list
              console.log("Open WiFi settings");
            }}
          > */}
            {/* <box>
              <label
                cssClasses={["toggle-label"]}
                hexpand
                halign={Gtk.Align.START}
                label={createBinding(wifi, "ssid").as(() => getWifiLabel())}
              />
              <Icon icon={arrow_svg} size={16} cssClasses={["arrow-icon"]} />
            </box> */}
          
        </box>
      )}

      {/* Bluetooth Toggle */}
      {bluetooth.adapter && (
        <box cssClasses={["toggle-row", "bluetooth-toggle"]}>
          <button
            cssClasses={createBinding(bluetooth, "isPowered").as(
              powered => powered ? ["toggle-button", "active"] : ["toggle-button"]
            )}
            onClicked={() => bluetooth.toggle()}
          >
            <Icon icon={bluetooth_svg} size={20} cssClasses={["toggle-icon"]} />
          </button>
          
          <button
            cssClasses={["toggle-info"]}
            hexpand
            onClicked={() => {
              // TODO: Open Bluetooth devices list
              console.log("Open Bluetooth settings");
            }}
          >
            <box>
              <label
                cssClasses={["toggle-label"]}
                hexpand
                halign={Gtk.Align.START}
                label={createBinding(bluetooth, "isPowered").as(() => getBluetoothLabel())}
              />
              <Icon icon={arrow_svg} size={16} cssClasses={["arrow-icon"]} />
            </box>
          </button>
        </box>
      )}
    </box>
  );
}