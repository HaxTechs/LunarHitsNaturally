import Pango from "gi://Pango";
import { Gtk } from "ags/gtk4";
import { Icon } from "../../../../global/components/Icon";
import {
  setSelectedNetwork,
  setShowPasswordDialog,
  setPasswordInput,
  createAccessPointManager,
} from "../../../../utils/wifi";
import { createComputed } from "ags";

const ICON_PATH = "src/global/assets/svg/wifi";
const lock_svg = `${ICON_PATH}/lock.svg`;
const check_svg = `${ICON_PATH}/check.svg`;

export function NetworkItem({ network }: { network: any }) {
  const apManager = createAccessPointManager(network);

  return (
    <button
      hexpand
      cssClasses={apManager.connectionClasses}
      sensitive={apManager.canConnect}
      onClicked={() => {
        if (!apManager.canConnect.peek()) return;

        if (apManager.requiresPasswordDialog()) {
          setSelectedNetwork(network);
          setShowPasswordDialog(true);
          setPasswordInput("");
        } else {
          apManager.connect();
        }
      }}
    >
      <box hexpand spacing={8}>
        {/* WiFi Signal Icon */}
        <image 
        iconName={apManager.displayInfo.as((info) => info.iconName)} />
        
        {/* Network Name */}
        <label
          label={apManager.displayInfo.as((info) => info.ssid)}
          maxWidthChars={15}
          ellipsize={Pango.EllipsizeMode.END}
          halign={Gtk.Align.START}
        />
        
        <box hexpand />

        {/* Secured Icon */}
        <Icon 
          icon={lock_svg} 
          size={16} 
          cssClasses={["lock-icon"]}
          visible={createComputed(() => {
            const info = apManager.displayInfo.peek();
            return info.secured && !info.isActive;  
          })}
        />
        
        {/* Active/Connected Icon */}
        <Icon 
          icon={check_svg} 
          size={18} 
          cssClasses={["check-icon"]}
          visible={createComputed(() => {
            const info = apManager.displayInfo.peek();
            return info.isActive;  
          })}
        />
      </box>
    </button>
  );
}