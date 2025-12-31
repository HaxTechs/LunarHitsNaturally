import Bluetooth from "gi://AstalBluetooth";
import { createBinding } from "ags";
import { bluetoothLabel } from "./state";

const bluetooth = Bluetooth.get_default();
const isPowered = createBinding(bluetooth, "isPowered");
const isConnected = createBinding(bluetooth, "isConnected");

export const bluetoothIcon = isPowered.as((powered) => {
  if (!powered) return "bluetooth-disabled-symbolic";
  const connected = isConnected.peek();
  if (connected) return "bluetooth-active-symbolic";
  return "bluetooth-disconnected-symbolic";
});

export { bluetoothLabel as bluetoothTooltip };

export const getBluetoothDeviceText = (device: Bluetooth.Device): string => {
  let batteryText = "";
  if (device.connected && device.battery_percentage > 0) {
    batteryText = ` ${Math.round(device.battery_percentage * 100)}%`;
  }
  return `${device.name}${batteryText}`;
};

export const getDeviceStatusText = (device: Bluetooth.Device): string => {
  if (device.connected) return "Connected";
  if (device.paired) return "Paired";
  return "Available";
};