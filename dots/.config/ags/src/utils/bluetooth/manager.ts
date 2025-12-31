import { createBinding, createComputed } from "ags";
import { timeout } from "ags/time";
import Bluetooth from "gi://AstalBluetooth";
import { setIsConnecting, hasBluetoothAgent } from "./state";
import { ensureBluetoothAgent, stopBluetoothAgent } from "./agent";
import { updateDeviceLists } from "./device-list";



export class BluetoothDeviceManager {
  private device: Bluetooth.Device;

  constructor(device: Bluetooth.Device) {
    this.device = device;
  }

  async connect(): Promise<boolean> {
    if (!this.canConnect.peek()) return false;

    return new Promise((resolve) => {
      setIsConnecting(true);
      this.device.connect_device(() => {
        setIsConnecting(false);
        const success = this.device.connected;
        console.log(
          `Connection ${success ? "successful" : "failed"} for ${this.device.name}`,
        );
      updateDeviceLists();
        resolve(success);
      });
    });
  }

  async disconnect(): Promise<boolean> {
    return new Promise((resolve) => {
      this.device.disconnect_device(() => {
        const success = !this.device.connected;
        console.log(
          `Disconnection ${success ? "successful" : "failed"} for ${this.device.name}`,
        );

      updateDeviceLists();
        resolve(success);
      });
    });
  }

  async pair(): Promise<boolean> {
    return new Promise(async (resolve) => {
      let agentWasStarted = false;
      if (!hasBluetoothAgent.peek()) {
        try {
          const agentStarted = await ensureBluetoothAgent();
          if (!agentStarted) {
            console.error("Failed to start Bluetooth agent");
            resolve(false);
            return;
          }
          agentWasStarted = true;
        } catch (error) {
          console.error("Error starting Bluetooth agent:", error);
          resolve(false);
          return;
        }
      }

      const pairedBinding = createBinding(this.device, "paired");
      let resolved = false;

      const unsubscribe = pairedBinding.subscribe(() => {
        const paired = pairedBinding.peek();
        if (paired && !resolved) {
          resolved = true;
          console.log(`Successfully paired with ${this.device.name}`);
          unsubscribe();
      updateDeviceLists();

          if (agentWasStarted) {
            console.log("Pairing successful, stopping Bluetooth agent");
            timeout(1000, async () => {
              try {
                await stopBluetoothAgent();
              } catch (error) {
                console.error("Error stopping Bluetooth agent:", error);
              }
            });
          }
          resolve(true);
        }
      });

      timeout(30000, async () => {
        if (!resolved) {
          resolved = true;
          console.log("Pairing timeout reached");
          unsubscribe();
          if (agentWasStarted) {
            try {
              await stopBluetoothAgent();
            } catch (error) {
              console.error("Error stopping Bluetooth agent after timeout:", error);
            }
          }
          resolve(false);
        }
      });

      try {
        console.log(`Initiating pairing with ${this.device.name}`);
        this.device.pair();
      } catch (error) {
        if (!resolved) {
          resolved = true;
          console.error("Error pairing device:", error);
          unsubscribe();
          if (agentWasStarted) {
            try {
              await stopBluetoothAgent();
            } catch (stopError) {
              console.error("Error stopping Bluetooth agent after pairing error:", stopError);
            }
          }
          resolve(false);
        }
      }
    });
  }

  unpair(): boolean {
    const bluetooth = Bluetooth.get_default();
    if (bluetooth?.adapter) {
      try {
        bluetooth.adapter.remove_device(this.device);
        console.log(`Unpaired device: ${this.device.name}`);
        return true;
      } catch (error) {
        console.error("Error unpairing device:", error);
        return false;
      }
    }
    return false;
  }

  toggleTrust(): boolean {
    try {
      const newTrustState = !this.device.trusted;
      this.device.set_trusted(newTrustState);
      console.log(
        `${this.device.name} trust: ${newTrustState ? "enabled" : "disabled"}`,
      );
      return true;
    } catch (error) {
      console.error("Error toggling device trust:", error);
      return false;
    }
  }

  get isConnected() {
    return createBinding(this.device, "connected");
  }

  get isPaired() {
    return createBinding(this.device, "paired");
  }

  get isTrusted() {
    return createBinding(this.device, "trusted");
  }

  get isConnecting() {
    return createBinding(this.device, "connecting");
  }

  get batteryPercentage() {
    return createBinding(this.device, "battery_percentage");
  }

  get displayInfo() {
    return createComputed(() => {
      const connected = this.isConnected.peek();
      const battery = this.batteryPercentage.peek();
      
      return {
        name: this.device.name || "Unknown Device",
        batteryText: connected && battery > 0 ? ` ${Math.round(battery * 100)}%` : "",
        isConnected: connected,
      };
    });
  }

  get canConnect() {
    return createComputed(() => {
      const paired = this.isPaired.peek();
      const connecting = this.isConnecting.peek();
      return paired && !connecting;
    });
  }

  get connectionIcon() {
    return createComputed((): string => {
      const connected = this.isConnected.peek();
      const connecting = this.isConnecting.peek();
      
      // Return icon names 
      if (connected) return "connected";
      if (connecting) return "connecting";
      return "disconnected";
    });
  }

  get trustIcon() {
    return createComputed(() => {
      const trusted = this.isTrusted.peek();
      return trusted ? "security-high-symbolic" : "security-low-symbolic";
    });
  }

  get pairIcon() {
    return createComputed(() => {
      const paired = this.isPaired.peek();
      return paired ? "network-transmit-receive-symbolic" : "network-offline-symbolic";
    });
  }

  get connectionClasses() {
    return createComputed(() => {
      const connected = this.isConnected.peek();
      return connected
        ? ["network-item-active", "bt-item"]
        : ["network-item", "bt-item"];
    });
  }

  get connectionTooltip() {
    return createComputed(() => {
      const connected = this.isConnected.peek();
      return connected ? "Disconnect" : "Connect";
    });
  }

  get trustTooltip() {
    return createComputed(() => {
      const trusted = this.isTrusted.peek();
      return trusted ? "Untrust" : "Trust";
    });
  }

  get pairTooltip() {
    return createComputed(() => {
      const paired = this.isPaired.peek();
      return paired ? "Unpair" : "Pair";
    });
  }
}

export const createDeviceManager = (device: Bluetooth.Device) => {
  return new BluetoothDeviceManager(device);
};