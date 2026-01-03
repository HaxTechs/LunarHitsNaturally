import { Gtk } from "ags/gtk4";
import { createState, onCleanup } from "ags";
import { Icon } from "../../../global/components/Icon";
import { NightLightManager, ToggleStateManager, sendNotification } from "../../../utils/toggleUtils";

const ICON_PATH = "src/global/assets/svg/Qs";
const nightlight_svg = `${ICON_PATH}/nightlight.svg`;
const nightlight_off_svg = `${ICON_PATH}/nightlight_off.svg`;

export function NightLightToggle() {
  const nightLight = NightLightManager.getInstance();
  const stateManager = ToggleStateManager.getInstance();
  
  const [isActive, setIsActive] = createState(nightLight.isActive());

  // Restore state on mount
  const savedState = stateManager.getState("nightLight", false);
  if (savedState && !isActive.peek()) {
    nightLight.start();
    setIsActive(true);
  }

  const toggle = async () => {
    const currentState = isActive.peek();
    
    if (currentState) {
      const success = nightLight.stop();
      if (success) {
        setIsActive(false);
        stateManager.updateState("nightLight", false);
        sendNotification("Night Light", "Disabled", "night-light-symbolic");
      }
    } else {
      const success = await nightLight.start();
      if (success) {
        setIsActive(true);
        stateManager.updateState("nightLight", true);
        sendNotification("Night Light", "Enabled - Screen will be warmer", "night-light-symbolic");
      }
    }
  };

  // Cleanup
  onCleanup(() => {
    stateManager.updateState("nightLight", isActive.peek());
  });

  return (
    <button
      cssClasses={isActive.as(
        (active) => active ? ["quick-toggle", "active"] : ["quick-toggle"]
      )}
      onClicked={toggle}
      tooltipText={isActive.as(
        (active) => active 
          ? "Disable Night Light\nClick to cool screen temperature" 
          : "Enable Night Light\nClick to warm screen temperature"
      )}
    >
      <box 
      orientation={Gtk.Orientation.VERTICAL} 
      spacing={8}
      halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
      >
        {/* Icon - Using custom SVG */}
        <Icon
          icon={isActive.as(
            (active) => active ? nightlight_svg : nightlight_off_svg
          )}
          size={24}
          cssClasses={["toggle-icon"]}
        />
        
        {/* Label */}
        {/* <label label="Night" cssClasses={["toggle-label"]} /> */}
      </box>
    </button>
  );
}