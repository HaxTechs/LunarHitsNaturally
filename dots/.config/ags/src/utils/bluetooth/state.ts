import { createState } from "ags";
import Bluetooth from "gi://AstalBluetooth";

export const [isExpanded, setIsExpanded] = createState(false);
export const [isScanning, setIsScanning] = createState(false);
export const [connectedDevices, setConnectedDevices] = createState<Bluetooth.Device[]>([]);
export const [pairedDevices, setPairedDevices] = createState<Bluetooth.Device[]>([]);
export const [availableDevices, setAvailableDevices] = createState<Bluetooth.Device[]>([]);
export const [isConnecting, setIsConnecting] = createState(false);
export const [selectedDevice, setSelectedDevice] = createState<Bluetooth.Device | null>(null);
export const [errorMessage, setErrorMessage] = createState("");
export const [hasBluetoothAgent, setHasBluetoothAgent] = createState(false);
export const [bluetoothAgent, setBluetoothAgent] = createState<any>(null);
export const [bluetoothLabel, setBluetoothLabel] = createState("Bluetooth off");

export const resetBluetoothState = () => {
  setIsExpanded(false);
  setSelectedDevice(null);
  setIsConnecting(false);
  setErrorMessage("");
};