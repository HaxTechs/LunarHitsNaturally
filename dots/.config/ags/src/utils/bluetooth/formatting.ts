import Bluetooth from "gi://AstalBluetooth";
import { createBinding, createComputed } from "ags";

const bluetooth = Bluetooth.get_default();
const isPowered = createBinding(bluetooth, "isPowered");
const isConnected = createBinding(bluetooth, "isConnected");
const devices = createBinding(bluetooth, "devices");

export const bluetoothIcon = createComputed(() => {
  const powered = isPowered.peek();
  const connected = isConnected.peek();
  
  if (!powered) return "bluetooth-disabled-symbolic";
  if (connected) return "bluetooth-active-symbolic";
  return "bluetooth-disconnected-symbolic";
});

export const bluetoothTooltip = createComputed(() => {
  const powered = isPowered.peek();
  const connected = isConnected.peek();
  const deviceList = devices.peek();  // Get reactive devices list
  
  if (!powered) return "Bluetooth off";
  
  if (connected && deviceList && deviceList.length > 0) {
    // Find the first connected device
    const connectedDevice = deviceList.find(d => d.connected && d.name);
    if (connectedDevice) {
      return connectedDevice.name;
    }
  }
  
  return "Bluetooth on";
});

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