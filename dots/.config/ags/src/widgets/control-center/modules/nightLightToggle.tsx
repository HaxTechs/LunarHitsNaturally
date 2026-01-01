import { Gtk } from "ags/gtk4";
import { createState, onCleanup } from "ags";
import { NightLightManager, ToggleStateManager, sendNotification } from "../../../utils/toggleUtils";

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
    // Optional: save current state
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
      <box orientation={Gtk.Orientation.VERTICAL} spacing={4}>
        <image
          iconName={isActive.as(
            (active) => active 
              ? "night-light-symbolic" 
              : "weather-clear-night-symbolic"
          )}
          pixelSize={24}
          cssClasses={["toggle-icon"]}
        />
        <label label="Night" cssClasses={["toggle-label"]} />
      </box>
    </button>
  );
}