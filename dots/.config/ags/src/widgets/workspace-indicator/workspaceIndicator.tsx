import app from "ags/gtk4/app";
import { Astal, Gtk } from "ags/gtk4";
import { createBinding } from "ags"; 
import { getCompositor } from "../../utils/compositor/hyprland";

export default function WorkspaceIndicator() {
  const compositor = getCompositor();
  let hideTimeout: number | null = null;

  return (
    <window
      name="workspace-indicator"
      namespace="workspace-indicator"
      visible={false}
      cssClasses={["transparent-window"]}
      exclusivity={Astal.Exclusivity.IGNORE}
      layer={Astal.Layer.OVERLAY}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.BOTTOM |
        Astal.WindowAnchor.LEFT |
        Astal.WindowAnchor.RIGHT
      }
      application={app}
      setup={(self) => {
        self.hook(compositor, "notify::focused-workspace", () => {
          self.visible = true;

          if (hideTimeout !== null) {
            clearTimeout(hideTimeout);
          }
          
          hideTimeout = setTimeout(() => {
            self.visible = false;
            hideTimeout = null;
          }, 800);
        });
      }}
    >
      <box
        cssClasses={["workspace-indicator-wrapper"]}
        halign={Gtk.Align.CENTER}
        valign={Gtk.Align.CENTER}
      >
        <box cssClasses={["glassy-card"]}>
          <label
            cssClasses={["workspace-label"]}
            label={createBinding(compositor, "focused-workspace").as(
              (ws) => ws?.id.toString() || "1"
            )}
          />
        </box>
      </box>
    </window>
  );
}
