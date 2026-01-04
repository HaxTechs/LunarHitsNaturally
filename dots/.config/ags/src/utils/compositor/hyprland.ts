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

export interface Client {
  address: string;
  title: string;
  class: string;
  workspace: number;
  monitor: string;
  floating: boolean;
  fullscreen: boolean;
  focused: boolean;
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
  readonly focusedClient: ReturnType<typeof createBinding>;
  readonly clients: ReturnType<typeof createConnection>;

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

    // Reactive focused client
    this.focusedClient = createBinding(
      this.hyprland,
      "focused-client"
    ).as((client: any | null): Client | null => {
      if (!client) return null;
      return {
        address: client.get_address(),
        title: client.get_title(),
        class: client.get_class(),
        workspace: client.get_workspace()?.get_id() || 0,
        monitor: client.get_monitor()?.get_name() || "",
        floating: client.get_floating(),
        fullscreen: client.get_fullscreen() !== 0,
        focused: true,
      };
    });

    // Reactive clients list with proper event handling
    const getClientsList = (): Client[] => {
      const focused = this.hyprland.get_focused_client();
      return this.hyprland.get_clients().map((client: any) => ({
        address: client.get_address(),
        title: client.get_title(),
        class: client.get_class(),
        workspace: client.get_workspace()?.get_id() || 0,
        monitor: client.get_monitor()?.get_name() || "",
        floating: client.get_floating(),
        fullscreen: client.get_fullscreen() !== 0,
        focused: client === focused,
      }));
    };

    this.clients = createConnection(
      getClientsList(),
      [this.hyprland, "client-added", getClientsList],
      [this.hyprland, "client-moved", getClientsList],
      [this.hyprland, "client-removed", getClientsList],
      [this.hyprland, "notify::focused-client", getClientsList],
    );
  }

  focusWorkspace(id: string | number): void {
    this.hyprland.dispatch("workspace", String(id));
  }

  focusClient(address: string): void {
    try {
      // Hyprland expects address without 0x prefix in some cases
      const cleanAddress = address.startsWith("0x") ? address.slice(2) : address;
      this.hyprland.dispatch("focuswindow", `address:0x${cleanAddress}`);
    } catch (e) {
      console.error("Failed to focus client:", e);
    }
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