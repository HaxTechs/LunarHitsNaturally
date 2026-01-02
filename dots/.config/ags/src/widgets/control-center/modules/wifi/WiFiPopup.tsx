import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createBinding, For, onCleanup } from "ags";
import { interval } from "ags/time";
import Network from "gi://AstalNetwork";
import app from "ags/gtk4/app";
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

  return (
    <window
      name="wifi-popup"
      namespace="wifi-popup"
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.NORMAL}
      keymode={Astal.Keymode.ON_DEMAND}
      visible={false}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.RIGHT
      }
      application={app}
      $={() => {
        const setupTimer = () => {
          scanTimer.peek()?.cancel();
          setScanTimer(null);

          if (network.wifi?.enabled) {
            const newTimer = interval(10000, () => {
              scanNetworks();
              getSavedNetworks();
            });
            setScanTimer(newTimer);
          }
        };

        setupTimer();

        onCleanup(() => {
          scanTimer.peek()?.cancel();
          setScanTimer(null);
        });
      }}
      $={(self: Astal.Window) => {
        // Click outside to close
        const controller = new Gtk.GestureClick();
        controller.connect("pressed", () => {
          self.set_visible(false);
        });

        // Keyboard handler
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_ctrl, keyval) => {
          if (keyval === Gdk.KEY_Escape) {
            self.set_visible(false);
            return true;
          }
          return false;
        });

        self.add_controller(controller);
        self.add_controller(keyController);
      }}
    >
      <box
        cssClasses={["wifi-popup-backdrop"]}
        hexpand
        vexpand
      >
        <box hexpand />
        <box
          cssClasses={["wifi-popup-container"]}
          valign={Gtk.Align.START}
          halign={Gtk.Align.END}
        >
          <box
            orientation={Gtk.Orientation.VERTICAL}
            cssClasses={["wifi-popup"]}
            $={(self: Gtk.Box) => {
              // Stop propagation so clicking inside doesn't close
              const controller = new Gtk.GestureClick();
              controller.connect("pressed", () => {
                return true; // Stop propagation
              });
              self.add_controller(controller);
            }}
          >
            {/* Header */}
            <box cssClasses={["wifi-popup-header"]}>
              <label
                label="WiFi Networks"
                cssClasses={["popup-title"]}
                halign={Gtk.Align.START}
                hexpand
              />
              <button
                cssClasses={["close-button"]}
                onClicked={() => {
                  const win = app.get_window("wifi-popup");
                  if (win) win.set_visible(false);
                }}
              >
                <image iconName="window-close-symbolic" pixelSize={16} />
              </button>
            </box>

            {/* Content */}
            <box
              orientation={Gtk.Orientation.VERTICAL}
              cssClasses={["wifi-popup-content"]}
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
                visible={savedNetworks.as((saved) => {
                  const filtered = saved.filter(
                    (ssid) => !availableNetworks.peek().some((n) => n.ssid === ssid)
                  );
                  return filtered.length > 0;
                })}
              >
                <label 
                  label="Saved Networks" 
                  cssClasses={["section-label"]}
                  halign={Gtk.Align.START}
                />
                <For each={savedNetworks}>
                  {(ssid) => {
                    const shouldShow = !availableNetworks
                      .peek()
                      .some((n) => n.ssid === ssid);
                    return (
                      <box cssClasses={["saved-network"]} visible={shouldShow}>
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
        </box>
      </box>
    </window>
  );
}