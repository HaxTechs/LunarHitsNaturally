import Bluetooth from "gi://AstalBluetooth";
import {
  setConnectedDevices,
  setPairedDevices,
  setAvailableDevices,
  setBluetoothLabel,
} from "./state";


export const updateDeviceLists = () => {
  const bluetooth = Bluetooth.get_default();
  
  if (!bluetooth || !bluetooth.devices) {
    console.warn(" Bluetooth not available");
    setConnectedDevices([]);
    setPairedDevices([]);
    setAvailableDevices([]);
    return;
  }

  const allDevices = bluetooth.devices;
  
  // Filter devices with names
  const validDevices = allDevices.filter(d => d.name != null);
  
  const connected = validDevices.filter(d => d.connected);
  const paired = validDevices.filter(d => d.paired && !d.connected);
  const available = validDevices.filter(d => !d.paired);
  
  setConnectedDevices(connected);
  setPairedDevices(paired);
  setAvailableDevices(available);
  
  updateBluetoothLabel(bluetooth, connected);
  
  console.log(`Devices updated: ${connected.length} connected, ${paired.length} paired, ${available.length} available`);
};

/**
 * Update Bluetooth label based on connection state
 */
function updateBluetoothLabel(bluetooth: Bluetooth.Bluetooth, connectedDevices: Bluetooth.Device[]) {
  if (!bluetooth.isPowered) {
    setBluetoothLabel("Bluetooth off");
    return;
  }
  
  if (bluetooth.isConnected && connectedDevices.length > 0) {
    const device = connectedDevices[0];
    setBluetoothLabel(device.name || "Unknown Device");
    return;
  }
  
  setBluetoothLabel("Bluetooth on");
}


export const startDeviceMonitoring = () => {
  const bluetooth = Bluetooth.get_default();
  
  if (!bluetooth) return;
  
  // Initial update
  updateDeviceLists();
  
  const deviceAddedId = bluetooth.connect("device-added", () => {
    console.log("Device added");
    updateDeviceLists();
  });
  
  const deviceRemovedId = bluetooth.connect("device-removed", () => {
    console.log("Device removed");
    updateDeviceLists();
  });
  
  const poweredId = bluetooth.connect("notify::is-powered", () => {
    console.log(" Power state changed");
    updateDeviceLists();
  });
  
  const connectedId = bluetooth.connect("notify::is-connected", () => {
    console.log(" Connection state changed");
    updateDeviceLists();
  });
  
  // Return cleanup function
  return () => {
    bluetooth.disconnect(deviceAddedId);
    bluetooth.disconnect(deviceRemovedId);
    bluetooth.disconnect(poweredId);
    bluetooth.disconnect(connectedId);
  };
};