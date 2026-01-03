import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Notifd from "gi://AstalNotifd";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/Qs";
const dnd_svg = `${ICON_PATH}/dnd.svg`; 
const dnd_off_svg = `${ICON_PATH}/dnd_off.svg`; 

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
      <box 
      // orientation={Gtk.Orientation.VERTICAL} 
      // spacing={8}
      halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
      >
        {/* Icon - Using custom SVG */}
        <Icon
          icon={createBinding(notifd, "dontDisturb").as(
            (dnd) => dnd ? dnd_svg : dnd_off_svg
          )}
          size={24}
          cssClasses={["toggle-icon"]}
        />
        
        {/* Label */}
        {/* <label
          label="DND"
          cssClasses={["toggle-label"]}
        /> */}
      </box>
    </button>
  );
}