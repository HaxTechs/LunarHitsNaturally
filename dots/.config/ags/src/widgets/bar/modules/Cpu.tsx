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

  return (
    <box cssClasses={["bar-hw-cpu-box", "module"]}>
      <CircularProgress
        percentage={createBinding(sysmon.cpu, "load")}
        size={40}
      >
        <button
          cssClasses={["cpu-inner"]}
          tooltipText={createBinding(sysmon.cpu, "frequency").as(
            (f) => `CPU: ${Math.round(f)} MHz`
          )}
        >
          <Icon icon={cpu_svg} cssClasses={["material-icon"]} />
        </button>
      </CircularProgress>
    </box>
  );
}