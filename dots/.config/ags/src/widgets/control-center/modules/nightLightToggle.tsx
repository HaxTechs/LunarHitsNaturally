import { Gtk } from "ags/gtk4";
import { createState, onCleanup } from "ags";
import { NightLightManager, ToggleStateManager, sendNotification } from "../../../utils/toggleUtils";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";

const ICON_PATH = "src/global/assets/svg/Qs";
const nightlight_svg = `${ICON_PATH}/nightlight.svg`;
const nightlight_off_svg = `${ICON_PATH}/nightlight_off.svg`;

export function NightLightToggle() {
  const HINT = "Night Light";
  const nightLight = NightLightManager.getInstance();
  const stateManager = ToggleStateManager.getInstance();
  
  const [isActive, setIsActive] = createState(nightLight.isActive());

  const savedState = stateManager.getState("nightLight", false);
  if (savedState && !isActive.peek()) {
    nightLight.start().then(() => setIsActive(true));
  }

  const toggle = async () => {
    const nextState = !isActive.peek();
    
    setIsActive(nextState);

    try {
      if (!nextState) {
        
        await nightLight.stop();
        stateManager.updateState("nightLight", false);
        sendNotification("Night Light", "Disabled", "night-light-symbolic");
      } else {
        
        const success = await nightLight.start();
        if (success) {
          stateManager.updateState("nightLight", true);
          sendNotification("Night Light", "Enabled", "night-light-symbolic");
        } else {
          setIsActive(false);
        }
      }
    } catch (e) {
      setIsActive(!nextState); 
    }
  };


  return (
    <button
      cssClasses={isActive((active) => active ? ["quick-toggle", "active"] : ["quick-toggle"])}
      onClicked={toggle}
      tooltipText={isActive((active) => active 
        ? "Disable Night Light" 
        : "Enable Night Light"
      )}
    >
      <Gtk.EventControllerMotion
        onEnter={() => setActionHoverHint(HINT)}
        onLeave={() => clearActionHoverHint(HINT)}
      />
      <box vexpand spacing={8} halign={Gtk.Align.CENTER} valign={Gtk.Align.CENTER}>
        <image
          iconName={isActive((active) => active ? "nightlight-symbolic" : "nightlight-off-symbolic")}
          pixelSize={24}
          cssClasses={["toggle-icon"]}
        />
      </box>
    </button>
  );
}
