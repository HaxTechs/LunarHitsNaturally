import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Network from "gi://AstalNetwork";
import { scanNetworks, getSavedNetworks } from "../../../../utils/wifi";
import { createComputed } from "ags";
import { createMarqueeText } from "../common/marquee";

export function WiFiBox() {
  const network = Network.get_default();
  const MARQUEE_WIDTH_PX = 56;
  const fullLabel = createComputed(() => {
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
  });
  const marqueeLabel = createMarqueeText(fullLabel, { width:6, speedMs: 480 });

  return (
    <box cssClasses={["wifi-box", "expandable-section"]}>
      {/* WiFi Toggle Header */}
      <box cssClasses={["wifi-header"]}>
        {/* Icon button - toggles WiFi on/off */}
        <button
          cssClasses={createBinding(network.wifi, "enabled").as(
            (enabled) => enabled ? ["toggle-button", "active"] : ["toggle-button"]
          )}
          onClicked={() => network.wifi.set_enabled(!network.wifi.enabled)}
        >
          <image
            iconName={"wifi-symbolic"}
            pixelSize={22}
            cssClasses={["toggle-icon"]}
          />
        </button>
        
        {/* Label button  */}
        <button
          cssClasses={["toggle-info"]}
          tooltipText={fullLabel}
          onClicked={() => {
            if (network.wifi.enabled) {
              // Scan networks before opening popup
              scanNetworks();
              getSavedNetworks();

              // Open WiFi popup
              const popup = app.get_window("wifi-popup");
              if (popup) {
                popup.set_visible(true);
              }
            }
          }}
        >
          <box cssClasses={["toggle-info-content"]} widthRequest={6} spacing={8}>
            <label
              cssClasses={["toggle-label"]}
              hexpand
              halign={Gtk.Align.START}
              label={marqueeLabel}
            />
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
