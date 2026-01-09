import { createBinding } from "ags";
import { Gtk } from "ags/gtk4";
import Gsk from "gi://Gsk";
import SystemMonitor from "../../../utils/sysmon";
import { CircularProgress } from "../../common/CircularProgress";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/hardware";
const memory_svg = `${ICON_PATH}/memory-symbolic.svg`;



export function Mem() {
  const sysmon = SystemMonitor.get_default();
  const memUsage = createBinding(sysmon.memory, "utilization");

  return (
    <box cssClasses={["bar-hw-module"]} spacing={4}>
      <CircularProgress percentage={memUsage} size={20}>
        <box cssClasses={["ram-inner"]}
          tooltipText={createBinding(sysmon.memory, "used").as(
            (used) => `RAM: ${used}`
          )}
        >
          <Icon 
          icon={memory_svg} 
          size={12} 
          cssClasses={["mem-icon"]}
          />
          
          <image 
          iconName={"memory-symbolic"}
cssClasses={["mem-icon"]}
          pixelSize={13}
          />

        </box>
      </CircularProgress>
      <label 
        cssClasses={["hw-percentage-label"]}
        label={memUsage.as(v => `${Math.round(v * 100)}`)} 
      />
    </box>
  );
}