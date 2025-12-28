import { createBinding } from "ags";
import { Gtk } from "ags/gtk4";
import Gsk from "gi://Gsk";
import SystemMonitor from "../../../utils/sysmon";
import { CircularProgress } from "../../common/CircularProgress";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/hardware";
const memory_svg = `${ICON_PATH}/memory.svg`;

export function Mem() {
  const sysmon = SystemMonitor.get_default();

  return (
    <box cssClasses={["bar-hw-ram-box", "module"]}>
      <CircularProgress
        percentage={createBinding(sysmon.memory, "utilization")}
        size={40}
        radiusFilled={true}
        inverted={true}
        startAt={-0.75}
        endAt={0.25}
        lineWidth={3.5}
        lineCap={Gsk.LineCap.ROUND}
      >
        <button
          cssClasses={["ram-inner", "icon-button"]}
          tooltipText={createBinding(sysmon.memory, "used").as(
            (used) => `RAM: ${used}`
          )}
        >
          <Icon icon={memory_svg} cssClasses={["material-icon"]} />
        </button>
      </CircularProgress>
    </box>
  );
}