// =============================================================================
// FILE 1: src/widgets/bar/modules/Workspaces.tsx
// =============================================================================

import { Gtk } from "ags/gtk4";
import hyprland from "gi://AstalHyprland";

export function Workspaces() {
  const hypr = hyprland.get_default();

  return (
    <box className="workspaces" spacing={4}>
      {bind(hypr, "workspaces").as((workspaces) => {
        // Filter and sort workspaces (1-10 only)
        const filtered = workspaces
          .filter((ws) => ws.id > 0 && ws.id <= 10)
          .sort((a, b) => a.id - b.id);

        return filtered.map((ws) => {
          const isFocused = bind(hypr, "focusedWorkspace").as(
            (fw) => fw?.id === ws.id
          );
          const isOccupied = ws.get_clients().length > 0;

          return (
            <button
              key={ws.id}
              className={isFocused.as((focused) =>
                focused
                  ? "workspace workspace-focused"
                  : isOccupied
                  ? "workspace workspace-occupied"
                  : "workspace workspace-empty"
              )}
              onClicked={() => hypr.dispatch("workspace", String(ws.id))}
              tooltipText={`Workspace ${ws.id}`}
            >
              <label label={String(ws.id)} />
            </button>
          );
        });
      })}
    </box>
  );
}

