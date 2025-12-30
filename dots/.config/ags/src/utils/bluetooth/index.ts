// State management
export {
  isExpanded,
  setIsExpanded,
  refreshIntervalId,
  setRefreshIntervalId,
  selectedDevice,
  setSelectedDevice,
  isConnecting,
  setIsConnecting,
  errorMessage,
  setErrorMessage,
  bluetoothAgent,
  hasBluetoothAgent,
  resetBluetoothState,
} from "./state";

// Types
export type { BluetoothIconType } from "./types";

// Formatting utilities
export {
  bluetoothIcon,
  bluetoothTooltip,
  getBluetoothDeviceText,
  getDeviceStatusText,
} from "./formatting";

// Agent management
export {
  BluetoothAgent,
  startBluetoothAgent,
  ensureBluetoothAgent,
  stopBluetoothAgent,
} from "./agent";

// Scanning operations
export { scanDevices, stopScan, isScanning } from "./scanning";

// Device Manager
export { BluetoothDeviceManager, createDeviceManager } from "./manager";