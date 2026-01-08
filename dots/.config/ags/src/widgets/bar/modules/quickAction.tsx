import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding, createComputed } from "ags";
import Network from "gi://AstalNetwork";
import Bluetooth from "gi://AstalBluetooth";
import { scanNetworks, getSavedNetworks } from "../../../utils/wifi";
import { NotificationBell } from "./NotificationBell";

function getWifiSignalIcon(strength: number): string {
  if (strength >= 80) return "network-wireless-signal-excellent-symbolic";
  if (strength >= 60) return "network-wireless-signal-good-symbolic";
  if (strength >= 40) return "network-wireless-signal-ok-symbolic";
  if (strength >= 20) return "network-wireless-signal-weak-symbolic";
  return "network-wireless-signal-none-symbolic";
}

function WiFiButton() {
  const network = Network.get_default();

  const wifiIcon = createComputed(() => {
    const wifi = network.wifi;
    if (!wifi || !wifi.enabled) {
      return "network-wireless-disabled-symbolic";
    }
    if (!wifi.ssid) {
      return "network-wireless-offline-symbolic";
    }
    return getWifiSignalIcon(wifi.strength);
  });

  const isActive = createComputed(() => {
    const wifi = network.wifi;
    return wifi?.enabled && wifi?.ssid !== null;
  });

  return (
    <button
      cssClasses={isActive.as((active) =>
        active ? ["quick-action-button", "active"] : ["quick-action-button"]
      )}
      onClicked={() => {
        const win = app.get_window("system-menu");
        
        if (win) {
          const currentVisible = win.get_visible();
          win.set_visible(!currentVisible);
        } else {
          console.error(" System menu window not found!");
        }
      }}
      tooltipText={createComputed(() => {
        const wifi = network.wifi;
        if (!wifi?.enabled) return "WiFi Off";
        if (!wifi.ssid) return "Not Connected";
        return `Connected to ${wifi.ssid}`;
      })}
    >
      <image iconName={wifiIcon} />
    </button>
  );
}

function BluetoothButton() {
  const bluetooth = Bluetooth.get_default();

  const btIcon = createComputed(() => {
    if (!bluetooth.is_powered) {
      return "bluetooth-disabled-symbolic";
    }
    
    const devices = bluetooth.get_devices();
    const connected = devices.some((d) => d.connected);
    
    return connected
      ? "bluetooth-active-symbolic"
      : "bluetooth-symbolic";
  });

  const isActive = createComputed(() => {
    return bluetooth.is_powered;
  });

  return (
    <button
      cssClasses={isActive.as((active) =>
        active ? ["quick-action-button", "active"] : ["quick-action-button"]
      )}
      onClicked={() => {
        if (bluetooth.is_powered) {
          // Open Bluetooth popup
          const popup = app.get_window("bluetooth-popup");
          if (popup) {
            popup.set_visible(true);
          }
        } else {
          // If Bluetooth is disabled, just enable it
          bluetooth.toggle();
        }
      }}
      tooltipText={createComputed(() => {
        if (!bluetooth.is_powered) return "Bluetooth Off";
        
        const devices = bluetooth.get_devices();
        const connected = devices.filter((d) => d.connected);
        
        if (connected.length === 0) return "Bluetooth On";
        if (connected.length === 1) return `Connected to ${connected[0].name}`;
        return `${connected.length} devices connected`;
      })}
    >
      <image iconName={btIcon} />
    </button>
  );
}


export function QuickActions() {
  return (
    <box cssClasses={["quick-actions-container"]} spacing={6}>
      <WiFiButton />
      <BluetoothButton />
      <NotificationBell />
    </box>
  );
}