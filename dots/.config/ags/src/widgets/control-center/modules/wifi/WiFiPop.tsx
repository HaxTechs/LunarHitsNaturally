import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { For, createComputed, onCleanup } from "ags";
import { interval } from "ags/time";
import Network from "gi://AstalNetwork";
import { Icon } from "../../../../global/components/Icon";
import { NetworkItem } from "./NetworkItem";
import { PasswordDialog } from "./PasswordDialog";
import {
  availableNetworks,
  savedNetworks,
  activeNetwork,
  showPasswordDialog,
  scanTimer,
  setScanTimer,
  scanNetworks,
  getSavedNetworks,
  disconnectNetwork,
  forgetNetwork,
} from "../../../../utils/wifi";

const ICON_PATH = "src/global/assets/svg/wifi";
const refresh_svg = `${ICON_PATH}/refresh.svg`;

export function WiFiPopup() {
  const network = Network.get_default();
  const wifi = network.wifi;
  const shouldShowSavedSection = createComputed(() => {
    const saved = savedNetworks();
    const available = new Set(availableNetworks().map((n) => n.ssid));
    return saved.some((ssid) => !available.has(ssid));
  });

  return (
    <window
      name="wifi-popup"
      namespace="wifi-popup"
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.IGNORE}
      keymode={Astal.Keymode.ON_DEMAND}
      visible={false}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.BOTTOM |
        Astal.WindowAnchor.LEFT |
        Astal.WindowAnchor.RIGHT
      }
      application={app}
      $={(self) => {
        // Setup timer for scanning
        const setupTimer = () => {
          scanTimer.peek()?.cancel();
          setScanTimer(null);

          if (wifi?.enabled) {
            const newTimer = interval(10000, () => {
              scanNetworks();
              getSavedNetworks();
            });
            setScanTimer(newTimer);
          }
        };

        const refreshWifiData = () => {
          scanNetworks();
          getSavedNetworks();
          setupTimer();
        };

        refreshWifiData();
        const wifiEnabledNotifyId = wifi?.connect("notify::enabled", refreshWifiData);
        const wifiSsidNotifyId = wifi?.connect("notify::ssid", refreshWifiData);
        const primaryNotifyId = network.connect("notify::primary", refreshWifiData);

        // ESC key handler
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_, keyval) => {
          if (keyval === Gdk.KEY_Escape) {
            self.hide();
            return true;
          }
          return false;
        });

        self.add_controller(keyController);

        onCleanup(() => {
          if (wifiEnabledNotifyId) wifi.disconnect(wifiEnabledNotifyId);
          if (wifiSsidNotifyId) wifi.disconnect(wifiSsidNotifyId);
          network.disconnect(primaryNotifyId);
          scanTimer.peek()?.cancel();
          setScanTimer(null);
        });
      }}
    >
      <overlay>
        {/* BASE LAYER */}
        <button
          cssClasses={["popup-backdrop"]}
          hexpand
          vexpand
          onClicked={() => {
            app.get_window("wifi-popup")?.hide();
          }}
        />

        {/* OVERLAY LAYER */}
        <box
          $type="overlay"
          cssClasses={["wifi-popup-window"]}
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          $={(self) => {
            const stopPropagation = new Gtk.GestureClick();
            
            stopPropagation.set_propagation_phase(Gtk.PropagationPhase.CAPTURE);
            
            stopPropagation.connect("pressed", () => {
            });
            
            self.add_controller(stopPropagation);
          }}
        >
          <box
            orientation={Gtk.Orientation.VERTICAL}
            cssClasses={["wifi-content"]}
          >
            {/* Password Dialog */}
            <box visible={showPasswordDialog}>
              <PasswordDialog />
            </box>

            {/* Available Networks */}
            <box orientation={Gtk.Orientation.VERTICAL}>
              <label 
                label="Available Networks" 
                cssClasses={["section-label"]}
                halign={Gtk.Align.START}
              />

              {/* Empty State */}
              <box visible={availableNetworks.as((networks) => networks.length === 0)}>
                <label
                  label="No networks found"
                  cssClasses={["empty-label"]}
                  halign={Gtk.Align.CENTER}
                  hexpand
                />
              </box>

              {/* Networks List */}
              <box
                orientation={Gtk.Orientation.VERTICAL}
                visible={availableNetworks.as((networks) => networks.length > 0)}
              >
                <For each={availableNetworks}>
                  {(network) => <NetworkItem network={network} />}
                </For>
              </box>
            </box>

            {/* Saved Networks */}
            <box
              orientation={Gtk.Orientation.VERTICAL}
              visible={shouldShowSavedSection}
            >
              <label 
                label="Saved Networks" 
                cssClasses={["section-label"]}
                halign={Gtk.Align.START}
              />
              <For each={savedNetworks}>
                {(ssid) => {
                  return (
                    <box
                      cssClasses={["saved-network"]}
                      visible={createComputed(
                        () => !availableNetworks().some((n) => n.ssid === ssid),
                      )}
                    >
                      <label label={ssid} halign={Gtk.Align.START} />
                      <box hexpand />
                      <button
                        label="Forget"
                        cssClasses={["forget-button", "secondary-button"]}
                        onClicked={() => forgetNetwork(ssid)}
                      />
                    </box>
                  );
                }}
              </For>
            </box>

            {/* Action Buttons */}
            <box cssClasses={["wifi-actions"]} spacing={8}>
              {/* Refresh Button */}
              <button
                cssClasses={["icon-button"]}
                onClicked={() => {
                  scanNetworks();
                  getSavedNetworks();
                }}
                tooltipText="Refresh"
              >
                <Icon icon={refresh_svg} size={18} />
              </button>

              <box hexpand />

              {/* Disconnect Button */}
              <button
                label="Disconnect"
                cssClasses={["disconnect-button", "secondary-button"]}
                visible={activeNetwork.as((active) => active !== null)}
                onClicked={() => {
                  const active = activeNetwork.peek();
                  if (active) disconnectNetwork(active.ssid);
                }}
              />
            </box>
          </box>
        </box>
      </overlay>
    </window>
  );
}
