import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Notifd from "gi://AstalNotifd";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";

export function DndToggle() {
  const HINT = "Do Not Disturb";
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
      <Gtk.EventControllerMotion
        onEnter={() => setActionHoverHint(HINT)}
        onLeave={() => clearActionHoverHint(HINT)}
      />
      <box 
      // orientation={Gtk.Orientation.VERTICAL} 
      // spacing={8}
      halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
      >
        {/* Icon - Using custom SVG */}
        <image
          iconName={createBinding(notifd, "dontDisturb").as(
            (dnd) => dnd ? "dnd-symbolic" : "dnd-off-symbolic"
          )}
          pixelSize={24}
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
