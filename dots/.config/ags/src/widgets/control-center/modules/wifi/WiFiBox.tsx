import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding, createState, For, onCleanup } from "ags";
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
import { createComputed } from "ags";

const ICON_PATH = "src/global/assets/svg/wifi";
const wifi_svg = `${ICON_PATH}/wifi.svg`;
const arrow_svg = `${ICON_PATH}/arrow.svg`;
const refresh_svg = `${ICON_PATH}/refresh.svg`;

export function WiFiBox() {
  const network = Network.get_default();
  const [isExpanded, setIsExpanded] = createState(false);

  return (
    <box
      orientation={Gtk.Orientation.VERTICAL}
      cssClasses={["wifi-box", "expandable-section"]}
    >
      {/* WiFi Toggle Header */}
      <box cssClasses={["wifi-header"]}>
        <button
          cssClasses={createBinding(network.wifi, "enabled").as(
            (enabled) => enabled ? ["toggle-button", "active"] : ["toggle-button"]
          )}
          onClicked={() => network.wifi.set_enabled(!network.wifi.enabled)}
        >
          <Icon icon={wifi_svg} size={20} cssClasses={["toggle-icon"]} />
        </button>
        
        <button
          cssClasses={["toggle-info"]}
          hexpand
          onClicked={() => {
            if (network.wifi.enabled) {
              setIsExpanded((prev) => !prev);
              if (!isExpanded.peek()) {
                scanNetworks();
                getSavedNetworks();
              }
            }
          }}
        >
          <box>
            <label
          cssClasses={["toggle-label"]}
          hexpand
          halign={Gtk.Align.START}
          label={createComputed(() => {
            const wifi = network.wifi;
            const wired = network.wired;
      
            if (wifi.enabled && wifi.ssid) {
              return wifi.ssid;  
            }
            
            if (wired && wired.internet === Network.Internet.CONNECTED) {
              return "Ethernet Connected";
            }
            
            if (wifi.enabled) {
              return "Not Connected";
            }

            return "WiFi Off";
          })}
        />
            <Icon 
              icon={arrow_svg} 
              size={16} 
              cssClasses={isExpanded.as(exp => 
                exp ? ["arrow-icon", "expanded"] : ["arrow-icon"]
              )}
            />
          </box>
        </button>
      </box>

      {/* Expandable Content */}
      <revealer
        transitionType={Gtk.RevealerTransitionType.SLIDE_DOWN}
        transitionDuration={300}
        revealChild={isExpanded}
        $={() => {
          const unsubscribeExpanded = isExpanded.subscribe(() => {
            const expanded = isExpanded.peek();

            if (expanded) {
              scanTimer.peek()?.cancel();
              setScanTimer(null);

              if (network.wifi?.enabled) {
                const newTimer = interval(10000, () => {
                  scanNetworks();
                  getSavedNetworks();
                });
                setScanTimer(newTimer);
              }
            } else {
              scanTimer.peek()?.cancel();
              setScanTimer(null);
            }
          });

          const windowListener = app.connect("window-toggled", (_, window) => {
            if (
              window.name === "system-menu" &&
              !window.visible &&
              isExpanded.peek()
            ) {
              setIsExpanded(false);
            }
          });

          onCleanup(() => {
            scanTimer.peek()?.cancel();
            setScanTimer(null);
            app.disconnect(windowListener);
            unsubscribeExpanded();
          });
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
      </revealer>
    </box>
  );
}