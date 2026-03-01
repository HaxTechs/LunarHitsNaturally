import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Network from "gi://AstalNetwork";
import { scanNetworks, getSavedNetworks } from "../../../../utils/wifi";
import { createComputed } from "ags";

const LABEL_WIDTH_PX = 15;
const MAX_LABEL_CHARS = 7;

function truncateLabel(text: string) {
  if (text.length <= MAX_LABEL_CHARS) return text;
  return text.slice(0, MAX_LABEL_CHARS).trimEnd();
}

export function WiFiBox() {
  const network = Network.get_default();

  const fullLabel = createComputed(() => {
    const wifi = network.wifi;
    const wired = network.wired;

    if (wifi.enabled && wifi.ssid) {
      return wifi.ssid;
    }

    if (wired && wired.internet === Network.Internet.CONNECTED) {
      return "Ethernet";
    }

    return wifi.enabled ? "On" : "Off";
  });

  const displayLabel = createComputed(() => truncateLabel(fullLabel()));

  return (
    <box cssClasses={["wifi-box", "expandable-section"]}>
      <box cssClasses={["wifi-header"]}>
        <button
          cssClasses={createBinding(network.wifi, "enabled").as(
            (enabled) => (enabled ? ["toggle-button", "active"] : ["toggle-button"]),
          )}
          onClicked={() => network.wifi.set_enabled(!network.wifi.enabled)}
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
