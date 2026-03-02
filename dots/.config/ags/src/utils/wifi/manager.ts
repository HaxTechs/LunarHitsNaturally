import { Accessor, createComputed } from "ags";
import Network from "gi://AstalNetwork";
import type { NetworkInfo } from "./types";
import { connectToNetwork, forgetNetwork } from "./network-operations";
import { savedNetworks, activeNetwork } from "./state";

export class AccessPointManager {
  private network: Network.Network;
  readonly displayInfo: Accessor<NetworkInfo>;
  readonly canConnect: Accessor<boolean>;
  readonly needsPassword: Accessor<boolean>;
  readonly connectionClasses: Accessor<string[]>;
  readonly statusIcon: Accessor<string | null>;

  constructor(network: Network.Network) {
    this.network = network;

    this.displayInfo = createComputed(() => {
      const saved = savedNetworks();
      const active = activeNetwork();

      return {
        ssid: this.network.ssid,
        strength: this.network.strength,
        secured: this.network.secured,
        isActive: active?.ssid === this.network.ssid,
        isSaved: saved.includes(this.network.ssid),
        iconName: this.network.iconName,
      } as NetworkInfo;
    });

    this.canConnect = createComputed(() => !this.displayInfo().isActive);

    this.needsPassword = createComputed(() => {
      const info = this.displayInfo();
      return info.secured && !info.isSaved;
    });

    this.connectionClasses = createComputed(() => {
      const info = this.displayInfo();
      return info.isActive
        ? ["network-item", "network-item-active"]
        : ["network-item"];
    });

    this.statusIcon = createComputed(() => {
      const info = this.displayInfo();
      if (info.isActive) return "object-select-symbolic";
      if (info.secured) return "network-wireless-encrypted-symbolic";
      return null;
    });
  }

  // Actions
  async connect(password?: string) {
    if (!this.canConnect.peek()) return false;
    return connectToNetwork(this.network.ssid, password);
  }

  async forpeek() {
    return forgetNetwork(this.network.ssid);
  }

  // Check if password is needed before attempting connection
  requiresPasswordDialog() {
    const info = this.displayInfo.peek();
    return info.secured && !info.isSaved;
  }
}

export const createAccessPointManager = (network: Network.Network) => {
  return new AccessPointManager(network);
};
