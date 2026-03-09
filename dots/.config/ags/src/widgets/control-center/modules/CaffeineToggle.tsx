import { Gtk } from "ags/gtk4";
import { createState, onCleanup } from "ags";
import { CaffeineManager, ToggleStateManager, sendNotification } from "../../../utils/toggleUtils";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";


export function CaffeineToggle() {
  const HINT = "Caffeine";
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
      <Gtk.EventControllerMotion
        onEnter={() => setActionHoverHint(HINT)}
        onLeave={() => clearActionHoverHint(HINT)}
      />
      <box 
      orientation={Gtk.Orientation.VERTICAL}
      halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
      >
        <image
          iconName={"caffeine-symbolic"}
          pixelSize={24}
          cssClasses={["toggle-icon"]}
        />

        {/* Label */}
        {/* <label label="Caffeine" cssClasses={["toggle-label"]} /> */}
      </box>
    </button>
  );
}
