import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Network from "gi://AstalNetwork";
import { scanNetworks, getSavedNetworks } from "../../../../utils/wifi";
import { createComputed } from "ags";

export function WiFiBox() {
  const network = Network.get_default();

  return (
    <box
      cssClasses={["wifi-box", "expandable-section"]}
    >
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
          hexpand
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