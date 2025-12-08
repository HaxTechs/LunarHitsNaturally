import { createBinding, createConnection } from "ags";

// Simplified types
export interface Workspace {
  id: number;
  name: string;
  focused: boolean;
  occupied: boolean;
  monitor: string;
}

export interface Monitor {
  name: string;
  width: number;
  height: number;
  x: number;
  y: number;
  focused: boolean;
  scale: number;
}

// Lazy import Hyprland
let Hyprland: any = null;
function getHyprland() {
  if (Hyprland !== null) return Hyprland;
  
  try {
    Hyprland = (globalThis as any).imports.gi.AstalHyprland;
    return Hyprland;
  } catch (error) {
    throw new Error("AstalHyprland library not installed");
  }
}


class HyprlandCompositor {
  readonly hyprland: any;
  readonly focusedWorkspace: ReturnType<typeof createBinding>;
  readonly workspaces: ReturnType<typeof createBinding>;
  readonly focusedMonitor: ReturnType<typeof createBinding>;
  readonly monitors: ReturnType<typeof createBinding>;

  constructor() {
    const HyprlandModule = getHyprland();
    this.hyprland = HyprlandModule.get_default();

    // Reactive focused workspace
    this.focusedWorkspace = createBinding(
      this.hyprland,
      "focused-workspace"
    ).as((workspace: any | null): Workspace | null => {
      if (!workspace) return null;
      return {
        id: workspace.get_id(),
        name: workspace.get_name(),
        focused: true,
        occupied: workspace.get_clients().length > 0,
        monitor: workspace.get_monitor()?.get_name() || "",
      };
    });

    // Reactive workspaces list
    this.workspaces = createBinding(this.hyprland, "workspaces").as(
      (workspaces: any[]): Workspace[] => {
        const focused = this.hyprland.get_focused_workspace();
        return workspaces.map((ws) => ({
          id: ws.get_id(),
          name: ws.get_name(),
          focused: ws === focused,
          occupied: ws.get_clients().length > 0,
          monitor: ws.get_monitor()?.get_name() || "",
        }));
      }
    );

    // Reactive focused monitor
    this.focusedMonitor = createBinding(
      this.hyprland,
      "focused-monitor"
    ).as((monitor: any | null): Monitor | null => {
      if (!monitor) return null;
      return {
        name: monitor.get_name(),
        width: monitor.get_width(),
        height: monitor.get_height(),
        x: monitor.get_x(),
        y: monitor.get_y(),
        focused: true,
        scale: monitor.get_scale(),
      };
    });

    // Reactive monitors list
    this.monitors = createBinding(this.hyprland, "monitors").as(
      (monitors: any[]): Monitor[] => {
        return monitors.map((m) => ({
          name: m.get_name(),
          width: m.get_width(),
          height: m.get_height(),
          x: m.get_x(),
          y: m.get_y(),
          focused: m.get_focused(),
          scale: m.get_scale(),
        }));
      }
    );
  }

  focusWorkspace(id: string | number): void {
    this.hyprland.dispatch("workspace", String(id));
  }

  isAvailable(): boolean {
    try {
      return !!this.hyprland;
    } catch {
      return false;
    }
  }
}

// Singleton instance
let compositorInstance: HyprlandCompositor | null = null;

export function getCompositor(): HyprlandCompositor {
  if (!compositorInstance) {
    compositorInstance = new HyprlandCompositor();
  }
  return compositorInstance;
}