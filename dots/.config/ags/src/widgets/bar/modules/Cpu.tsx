import { createBinding } from "ags";
import { Gtk } from "ags/gtk4";
import Gsk from "gi://Gsk";
import SystemMonitor from "../../../utils/sysmon";  
import { CircularProgress } from "../../common/CircularProgress";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/hardware";
const cpu_svg = `${ICON_PATH}/cpu.svg`;

export function Cpu() {
  const sysmon = SystemMonitor.get_default();
  const cpuLoad = createBinding(sysmon.cpu, "load");

  return (
    <box cssClasses={["bar-hw-module"]} spacing={4}
              tooltipText={createBinding(sysmon.cpu, "frequency").as(
            (f) => `CPU: ${Math.round(f)} MHz`
          )}

    >
      <CircularProgress percentage={cpuLoad} size={20}>
        <box 
        cssClasses={["cpu-inner"]}
        halign={Gtk.Align.CENTER}
        valign={Gtk.Align.CENTER}
        hexpand
        vexpand
        >
          <image iconName="cpu-symbolic" pixelSize={13} cssClasses={["cpu-icon"]} />
        </box>
      </CircularProgress>
      <label 
        cssClasses={["hw-percentage-label"]}
        label={cpuLoad.as(v => `${Math.round(v * 100)}`)} 
      />
    </box>
  );
}