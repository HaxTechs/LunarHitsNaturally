import Bluetooth from "gi://AstalBluetooth";
import { setIsScanning } from "./state";
import { updateDeviceLists } from "./device-list";

export const scanDevices = (): boolean => {
  const bluetooth = Bluetooth.get_default();
  if (bluetooth?.adapter) {
    try {
      if (bluetooth.adapter.discovering) {
        console.log("ℹ️  Already scanning");
        return true;
      }
      
      bluetooth.adapter.start_discovery();
      setIsScanning(true);
      
      updateDeviceLists();
      
      return true;
    } catch (error) {
      console.error(" Failed to start scan:", error);
      setIsScanning(false);
      return false;
    }
  }
  return false;
};

export const stopScan = (): boolean => {
  const bluetooth = Bluetooth.get_default();
  if (bluetooth?.adapter) {
    const discovering = bluetooth.adapter.discovering;
    console.log(`🔍 Discovering state: ${discovering}`);
    
    if (!discovering) {
      setIsScanning(false);
      console.log("ℹ️  Not scanning, nothing to stop");
      return true;
    }
    
    try {
      bluetooth.adapter.stop_discovery();
      setIsScanning(false);
      console.log("Stopped Bluetooth scan");
      
      updateDeviceLists();
      
      return true;
    } catch (error) {
      console.error(" Failed to stop scan:", error);
      setIsScanning(false);
      return true;
    }
  }
  return false;
};

export const isScanning = (): boolean => {
  const bluetooth = Bluetooth.get_default();
  return bluetooth?.adapter?.discovering || false;
};