import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Battery from "gi://AstalBattery";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/Qs";
const battery_svg = `${ICON_PATH}/battery.svg`;

// Convert seconds to human-readable time
function toTime(seconds: number): string {
  if (seconds <= 0) return "";
  
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  
  if (hours > 0) {
    return `${hours}h ${minutes}m`;
  }
  return `${minutes}m`;
}

export function BatteryBox() {
  const battery = Battery.get_default();

  return (
    <box
      cssClasses={["battery-box"]}
      visible={createBinding(battery, "isPresent")}
    >
      <box cssClasses={["battery-info"]} spacing={8}>
        {/* Battery Icon */}
        <Icon icon={battery_svg} cssClasses={["material-icon"]} />
        
        {/* Battery Percentage */}
        <label
          cssClasses={["battery-percent"]}
          label={createBinding(battery, "percentage").as(
            p => `${Math.round(p * 100)}%`
          )}
        />
        
        {/* Time Remaining (when discharging) */}
        <label
          cssClasses={["battery-time"]}
          hexpand
          halign={Gtk.Align.END}
          visible={createBinding(battery, "charging").as(c => !c)}
          label={createBinding(battery, "timeToEmpty").as(t => toTime(t))}
        />
        
        {/* Charging Indicator */}
        <label
          cssClasses={["battery-charging"]}
          hexpand
          halign={Gtk.Align.END}
          visible={createBinding(battery, "charging")}
          label="Charging"
        />
      </box>
    </box>
  );
}