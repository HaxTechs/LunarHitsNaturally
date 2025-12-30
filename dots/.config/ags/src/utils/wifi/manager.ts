import { createComputed } from "ags";
import Network from "gi://AstalNetwork";
import type { NetworkInfo } from "./types";
import { connectToNetwork, forgetNetwork } from "./network-operations";
import { savedNetworks, activeNetwork } from "./state";

export class AccessPointManager {
  private network: Network.Network;

  constructor(network: Network.Network) {
    this.network = network;
  }

  // Actions
  async connect(password?: string) {
    if (!this.canConnect.get()) return false;
    return connectToNetwork(this.network.ssid, password);
  }

  async forget() {
    return forgetNetwork(this.network.ssid);
  }

  // Check if password is needed before attempting connection
  requiresPasswordDialog() {
    const info = this.displayInfo.get();
    return info.secured && !info.isSaved;
  }

  get displayInfo() {
    return createComputed(() => {
      const saved = savedNetworks.get();
      const active = activeNetwork.get();
      
      return {
        ssid: this.network.ssid,
        strength: this.network.strength,
        secured: this.network.secured,
        isActive: active?.ssid === this.network.ssid,
        isSaved: saved.includes(this.network.ssid),
        iconName: this.network.iconName,
      } as NetworkInfo;
    });
  }

  get canConnect() {
    return createComputed(() => !this.displayInfo.get().isActive);
  }

  get needsPassword() {
    return createComputed(() => {
      const info = this.displayInfo.get();
      return info.secured && !info.isSaved;
    });
  }

  get connectionClasses() {
    return createComputed(() => {
      const info = this.displayInfo.get();
      return info.isActive
        ? ["network-item", "network-item-active"]
        : ["network-item"];
    });
  }

  get statusIcon() {
    return createComputed(() => {
      const info = this.displayInfo.get();
      if (info.isActive) return "object-select-symbolic";
      if (info.secured) return "network-wireless-encrypted-symbolic";
      return null;
    });
  }
}

export const createAccessPointManager = (network: Network.Network) => {
  return new AccessPointManager(network);
};