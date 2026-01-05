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
      <box vexpand spacing={8} halign={Gtk.Align.CENTER} valign={Gtk.Align.CENTER}>
        <Icon
          icon={isActive((active) => active ? nightlight_svg : nightlight_off_svg)}
          size={24}
          cssClasses={["toggle-icon"]}
        />
      </box>
    </button>
  );
}