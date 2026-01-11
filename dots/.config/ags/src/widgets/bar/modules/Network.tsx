import { createBinding } from "ags";
import { Gtk } from "ags/gtk4";
import Gsk from "gi://Gsk";
import Network from "gi://AstalNetwork";
import SystemMonitor from "../../../utils/sysmon";
import { CircularProgress } from "../../common/CircularProgress";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/hardware";
const network_svg = `${ICON_PATH}/network.svg`;

export function Net() {
  const network = Network.get_default();
  const sysmon = SystemMonitor.get_default();

  const getNetIcon = (net: typeof network) => {
    if (net.primary === Network.Primary.WIRED) {
      return "network-wired-symbolic";
    }

    if (net.wifi?.icon_name) {
      return net.wifi.icon_name;
    }
    
    return "network-offline-symbolic";
  };

  const getNetText = (conn: Network.Connectivity, net: typeof network) => {
    // No connection
    if (conn === Network.Connectivity.UNKNOWN) return "Unknown connection";
    if (conn === Network.Connectivity.NONE) return "No connection";

    // Wired
    if (net.primary === Network.Primary.WIRED) return "Wired";

    // WiFi
    const wifi = net.wifi;
    if (!wifi) return "No WiFi";
    
    switch (wifi.internet) {
      case Network.Internet.CONNECTED:
        return wifi.ssid || "Connected";
      case Network.Internet.CONNECTING:
        return "Connecting...";
      case Network.Internet.DISCONNECTED:
        return "Disconnected";
      default:
        return "Unknown";
    }
  };


  const MAX_SPEED = 10485760;
  const networkUsage = createBinding(sysmon.network, "downloadSpeed").as(
    (speed) => Math.min(speed / MAX_SPEED, 1)
  );

  return (
    <box 
    cssClasses={["bar-hw-net-box", "module"]}
    spacing={4}
    >
      <CircularProgress
        percentage={networkUsage}
        size={21}
      >
        <button
          cssClasses={["net-inner", "hw-icon-button"]}
          tooltipText={createBinding(network, "connectivity").as(
            (connectivity) => {
              const status = getNetText(connectivity, network);
              const down = sysmon.network.downloadFormatted;
              const up = sysmon.network.uploadFormatted;
              return `${status}\n↓ ${down}\n↑ ${up}`;
            }
          )}
        >
          <image 
          pixelSize={13}
          iconName={"network-symbolic"} 
          cssClasses={["net-icon"]} />
        </button>
      </CircularProgress>
      <label 
        cssClasses={["hw-percentage-label"]}
        label={createBinding(sysmon.network, "downloadFormatted")} 
      />
    </box>
  );
}