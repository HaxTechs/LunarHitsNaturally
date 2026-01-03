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

  // Restore state on mount
  const savedState = stateManager.getState("caffeine", false);
  if (savedState && !isActive.peek()) {
    caffeine.enable();
    setIsActive(true);
  }

  const toggle = async () => {
    const currentState = isActive.peek();
    
    if (currentState) {
      const success = await caffeine.disable();
      if (success) {
        setIsActive(false);
        stateManager.updateState("caffeine", false);
        sendNotification("Caffeine Mode", "Disabled - Idle management resumed", "system-run-symbolic");
      }
    } else {
      const success = caffeine.enable();
      if (success) {
        setIsActive(true);
        stateManager.updateState("caffeine", true);
        sendNotification("Caffeine Mode", "Enabled - System will stay awake", "emoji-nature-symbolic");
      }
    }
  };

  // Cleanup
  onCleanup(() => {
    stateManager.updateState("caffeine", isActive.peek());
  });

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