import { Gtk } from "ags/gtk4";
import hyprland from "gi://AstalHyprland";

export function Workspaces() {
  const hypr = hyprland.get_default();

  const existingWorkspaces = hypr.get_workspaces();
  const focused = hypr.get_focused_workspace();

  const allWorkspaceIds = Array.from({ length: 10 }, (_, i) => i + 1);

  return (
    <box cssName="workspaces" spacing={6}>
      {allWorkspaceIds.map((id) => {
        const ws = existingWorkspaces.find((w: any) => w.id === id);
        const isFocused = focused?.id === id;
        const isOccupied = ws ? ws.get_clients().length > 0 : false;
        
        // --- CRITICAL FIX: Build the array for cssClasses ---
        const classes = ["workspace"];

        if (isFocused) {
          classes.push("workspace-focused");
        } else if (isOccupied) {
          classes.push("workspace-occupied");
        } else {
          classes.push("workspace-empty");
        }

        return (
          <button
            // Use cssClasses property and pass the array of classes
            cssClasses={classes}
            onClicked={() => {
              hypr.dispatch("workspace", String(id));
            }}
            tooltipText={`Workspace ${id}`}
          >
            <label label={String(id)} />
          </button>
        );
      })}
    </box>
  );
}