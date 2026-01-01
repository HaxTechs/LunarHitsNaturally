import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Notifd from "gi://AstalNotifd";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/Qs";
const dnd_enabled_svg = `${ICON_PATH}/notifications-disabled.svg`; 
const dnd_disabled_svg = `${ICON_PATH}/notifications.svg`; 

export function DndToggle() {
  const notifd = Notifd.get_default();

  return (
    <button
      cssClasses={createBinding(notifd, "dontDisturb").as(
        (dnd) => dnd ? ["quick-toggle", "active"] : ["quick-toggle"]
      )}
      onClicked={() => {
        const currentDnd = notifd.get_dont_disturb();
        notifd.set_dont_disturb(!currentDnd);
      }}
      tooltipText={createBinding(notifd, "dontDisturb").as(
        (dnd) => dnd ? "Disable Do Not Disturb" : "Enable Do Not Disturb"
      )}
    >
      <box orientation={Gtk.Orientation.VERTICAL} spacing={4}>
        {/* Icon - Using standard GTK icons as fallback */}
        <image
          iconName={createBinding(notifd, "dontDisturb").as(
            (dnd) => dnd 
              ? "notifications-disabled-symbolic" 
              : "preferences-system-notifications-symbolic"
          )}
          pixelSize={24}
          cssClasses={["toggle-icon"]}
        />
        
        {/* Label */}
        <label
          label="DND"
          cssClasses={["toggle-label"]}
        />
      </box>
    </button>
  );
}