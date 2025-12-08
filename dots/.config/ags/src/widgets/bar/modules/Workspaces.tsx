import { Gtk } from "ags/gtk4";
import { For } from "ags";
import { getCompositor } from "../../../utils/compositor/hyprland";


export function Workspaces() {
  const compositor = getCompositor();
  
  const MAX_WORKSPACES = 8;

  const workspaceButtons = compositor.workspaces.as((wss) => {
    const activeWorkspaces = wss
      .filter((ws) => {
        const id = Number(ws.id);
        return !(id >= -99 && id <= -2);
      })
      .sort((a, b) => Number(a.id) - Number(b.id));

    return [...Array(MAX_WORKSPACES)].map((_, i) => {
      const id = i + 1;
      const ws = activeWorkspaces.find((w) => Number(w.id) === id);

      return {
        id,
        workspace: ws,
        visible: true, // Always show all workspaces
        isActive: ws !== undefined,
      };
    });
  });

  return (
    <box cssClasses={["workspaces"]} spacing={6}>
      <For each={workspaceButtons}>
        {(buttonData) => (
          <button
            visible={buttonData.visible}
            cssClasses={compositor.focusedWorkspace.as((fw) => {
              const classes: string[] = ["workspace"];
              const ws = buttonData.workspace;

              // Empty workspace (no windows)
              if (!ws) {
                classes.push("workspace-empty");
                return classes;
              }

              // Check if this is the focused workspace
              const isFocused =
                fw &&
                String(ws.id) === String(fw.id) &&
                ws.monitor === fw.monitor;

              // Apply appropriate class
              if (isFocused) {
                classes.push("workspace-focused");
              } else if (ws.occupied) {
                classes.push("workspace-occupied");
              } else {
                classes.push("workspace-empty");
              }

              return classes;
            })}
            onClicked={() => {
              console.log(`📍 Switching to workspace ${buttonData.id}`);
              compositor.focusWorkspace(buttonData.id);
            }}
            tooltipText={`Workspace ${buttonData.id}`}
          >
            <label label={String(buttonData.id)} />
          </button>
        )}
      </For>
    </box>
  );
}