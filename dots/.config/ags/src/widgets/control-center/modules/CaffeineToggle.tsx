import { Gtk } from "ags/gtk4";
import { createState, onCleanup } from "ags";
import { Icon } from "../../../global/components/Icon";
import { CaffeineManager, ToggleStateManager, sendNotification } from "../../../utils/toggleUtils";

const ICON_PATH = "src/global/assets/svg/Qs";
const caffeine_svg = `${ICON_PATH}/caffeine.svg`;

export function CaffeineToggle() {
  const caffeine = CaffeineManager.getInstance();
  const stateManager = ToggleStateManager.getInstance();
  
  const [isActive, setIsActive] = createState(caffeine.isActive());

 const toggle = async () => {
    const nextState = !isActive.peek();
    
    setIsActive(nextState);
    
    try {
      if (nextState) {
        caffeine.enable();
        stateManager.updateState("caffeine", true);
        sendNotification("Caffeine", "System will stay awake", "emoji-nature-symbolic");
      } else {
        await caffeine.disable();
        stateManager.updateState("caffeine", false);
        sendNotification("Caffeine", "Idle management resumed", "system-run-symbolic");
      }
    } catch (e) {
      setIsActive(!nextState);
    }
  };


  return (
    <button

      cssClasses={isActive.as(
        (active) => active ? ["quick-toggle", "active"] : ["quick-toggle"]
      )}
      onClicked={toggle}
      tooltipText={isActive.as(
        (active) => active 
          ? "Disable Caffeine Mode\nSystem will lock when idle" 
          : "Enable Caffeine Mode\nPrevent system from sleeping"
      )}
    >
      <box 
      orientation={Gtk.Orientation.VERTICAL}
      halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
      >
        <Icon
          icon={caffeine_svg}
          size={24}
          cssClasses={["toggle-icon"]}
        />

        {/* Label */}
        {/* <label label="Caffeine" cssClasses={["toggle-label"]} /> */}
      </box>
    </button>
  );
}