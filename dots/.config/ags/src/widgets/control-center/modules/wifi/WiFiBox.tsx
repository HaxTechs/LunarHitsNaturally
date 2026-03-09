import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Network from "gi://AstalNetwork";
import { scanNetworks, getSavedNetworks } from "../../../../utils/wifi";
import { createComputed } from "ags";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../../services/ui/actionHint";

const LABEL_WIDTH_PX = 15;
const MAX_LABEL_CHARS = 7;

function truncateLabel(text: string) {
  if (text.length <= MAX_LABEL_CHARS) return text;
  return text.slice(0, MAX_LABEL_CHARS).trimEnd();
}

export function WiFiBox() {
  const HINT = "WiFi";
  const network = Network.get_default();
  const wifiEnabled = createBinding(network.wifi, "enabled");
  const wifiSsid = createBinding(network.wifi, "ssid");
  const wifiInternet = createBinding(network.wifi, "internet");
  const primary = createBinding(network, "primary");

  const fullLabel = createComputed(() => {
    const enabled = wifiEnabled();
    const ssid = wifiSsid();
    const internet = wifiInternet();
    const connectionPrimary = primary();

    if (enabled && ssid) {
      return ssid;
    }

    if (connectionPrimary === Network.Primary.WIRED) {
      return "Ethernet";
    }

    if (enabled && internet === Network.Internet.CONNECTING) {
      return "Connecting";
    }

    return enabled ? "On" : "Off";
  });

  const displayLabel = createComputed(() => truncateLabel(fullLabel()));

  return (
    <box cssClasses={["wifi-box", "expandable-section"]}>
      <Gtk.EventControllerMotion
        onEnter={() => setActionHoverHint(HINT)}
        onLeave={() => clearActionHoverHint(HINT)}
      />
      <box cssClasses={["wifi-header"]}>
        <button
          cssClasses={createBinding(network.wifi, "enabled").as(
            (enabled) => (enabled ? ["toggle-button", "active"] : ["toggle-button"]),
          )}
          onClicked={() => {
            const nextState = !network.wifi.enabled;
            network.wifi.set_enabled(nextState);
            scanNetworks();
            if (nextState) getSavedNetworks();
          }}
        >
          <image
            iconName={"wifi-symbolic"}
            pixelSize={22}
            cssClasses={["toggle-icon"]}
          />
        </button>

        <button
          cssClasses={["toggle-info"]}
          tooltipText={fullLabel}
          onClicked={() => {
            if (network.wifi.enabled) {
              scanNetworks();
              getSavedNetworks();

              const popup = app.get_window("wifi-popup");
              if (popup) {
                popup.set_visible(true);
              }
            }
          }}
        >
          <box cssClasses={["toggle-info-content"]} spacing={8}>
            <overlay
              cssClasses={["toggle-text-overlay"]}
              widthRequest={LABEL_WIDTH_PX}
              hexpand={false}
            >
              <label
                cssClasses={["toggle-label", "toggle-fade-label"]}
                xalign={0}
                singleLineMode
                label={displayLabel}
              />
              <box
                $type="overlay"
                cssClasses={["toggle-fade-mask"]}
                canTarget={false}
                halign={Gtk.Align.END}
              />
            </overlay>

            <image
              iconName={"arrow-symbolic"}
              pixelSize={16}
              cssClasses={["arrow-icon"]}
            />
          </box>
        </button>
      </box>
    </box>
  );
}
