# Notes on AGS Development

As I go through the process of moving our original source code to this directory (default AGS config that works), I plan to take these notes for you.

## Default AGS Bar and Style

Note something in the default AGS bar and style:

```typescript
import app from "ags/gtk4/app"
import { Astal, Gtk, Gdk } from "ags/gtk4"
import { execAsync } from "ags/process"
import { createPoll } from "ags/time"

export default function Bar(gdkmonitor: Gdk.Monitor) {
  const time = createPoll("", 1000, "date")
  const { TOP, LEFT, RIGHT } = Astal.WindowAnchor

  return (
    <window
      visible
      name="bar"
      class="Bar"
      gdkmonitor={gdkmonitor}
      exclusivity={Astal.Exclusivity.EXCLUSIVE}
      anchor={TOP | LEFT | RIGHT}
      application={app}
    >
      <centerbox cssName="centerbox">
        <box cssName="bar-section bar-left" halign={Gtk.Align.START} hexpand={true}>
          <Workspaces />
        </box>
        <button
          $type="start"
          onClicked={() => execAsync("echo hello").then(console.log)}
          hexpand
          halign={Gtk.Align.CENTER}
        >
          <label label="Welcome to AGS!" />
        </button>
        <box $type="center" />
        <menubutton $type="end" hexpand halign={Gtk.Align.CENTER}>
          <label label={time} />
          <popover>
            <Gtk.Calendar />
          </popover>
        </menubutton>
      </centerbox>
    </window>
  )
}
```

Notice that the bar is a window with a centerbox (not bar-centerbox; for this one, I don't really get it why centerbox and why bar-centerbox). The centerbox has three children: a box, a button, and a menubutton. The box has a class name of "bar-section bar-left". The button has a class name of "start". The menubutton has a class name of "end". And also it's using `cssName` not `className`, and it's also using `time` from `ags/time`. Try to learn from it for our future development.

Also notice that the `style.scss` is using the following:

```scss
// https://gitlab.gnome.org/GNOME/gtk/-/blob/gtk-3-24/gtk/theme/Adwaita/_colors-public.scss
$fg-color: #{"@theme_fg_color"};
$bg-color: #{"@theme_bg_color"};

window.Bar {
  background: transparent;
  color: $fg-color;
  font-weight: bold;

  > centerbox {
    background: $bg-color;
    border-radius: 10px;
    margin: 8px;
  }

  button {
    border-radius: 8px;
    margin: 2px;
  }
}
```

Notice that the styling to the bar is `window.Bar` not "bar or Bar alone" and the centerbox is a child of the window. I don't know if it's supposed to be that way so included it just in case.

## Matshell Workspace Implementation Overview

### Core Architecture Components

Matshell implements a modular desktop shell with three primary subsystems that enable compositor-agnostic development while maintaining Hyprland-specific optimizations.

#### 1. Notification Handling System

**Live vs Stored Notifications Architecture**

The notification system uses a dual-state approach with `utils/notifd/` providing the backend:

**Live Notifications** (`widgets/notifications/main.tsx`):

- Real-time popup notifications with auto-dismiss (3-second timeout)
- Positioned top-right with DND (Do Not Disturb) integration
- Reactive visibility based on `notifd.dont-disturb` and notification count

**Stored Notifications** (`widgets/system-menu/modules/notification-center/`):

- Persistent notification center in system menu
- "New" vs "Earlier" sections with seen/unseen states
- Configurable display limit via `notification-center.max-notifications`

**Adapter Pattern for Data Transformation**

```typescript
// utils/notifd/adapters.ts - Fixed with type assertions
export function liveToDisplay(notification: Notifd.Notification): DisplayNotification {
  const convertedActions = (notification.actions || []).map((action: any) => ({
    label: action.label || action.name || action.text || String(action),
    action: action.id || action.key || action.action || String(action),
  }));
  // ... conversion logic
}
```

**Key Implementation Details:**

- **Type Safety:** Uses `any` casting for GObject introspection objects (standard AGS pattern)
- **Fallback Chains:** Robust property access with multiple fallbacks (`action.label || action.name || action.text`)
- **Time Scaling:** Live notifications use milliseconds, stored use seconds (multiplied by 1000)

**Manager Singleton Pattern**

```typescript
// utils/notifd/manager.ts
export const notificationManager = createRoot(() => {
  const manager = new NotificationManager();
  return manager;
});
```

Provides reactive accessors:

- `activeNotifications` - All stored notifications
- `limitedActiveNotifications` - Respects max-notifications config
- `unreadCount` - Computed unread badge value

#### 2. Compositor Utilities (Hyprland Focus)

**Abstract Compositor Interface**

```typescript
// utils/compositor/types.ts
export interface CompositorAdapter {
  readonly name: string;
  readonly focusedMonitor: Accessor<Monitor | null>;
  readonly monitors: Accessor<Monitor[]>;
  readonly focusedWorkspace: Accessor<Workspace | null>;
  readonly workspaces: Accessor<Workspace[]>;
  readonly focusedClient: Accessor<Client | null>;
  readonly clients: Accessor<Client[]>;

  isAvailable(): boolean;
  focusWorkspace(id: string | number): void;
  focusClient?(address: string): void;
  matchMonitor(compositorMonitor: Monitor): Gdk.Monitor | null;
}
```

**Hyprland Implementation**

```typescript
// utils/compositor/hyprland.ts
@register({ GTypeName: "HyprlandAdapter" })
export class HyprlandAdapter extends GObject.Object implements CompositorAdapter {
  readonly hyprland: any; // GObject introspection

  constructor() {
    super();
    const HyprlandModule = getHyprland();
    this.hyprland = HyprlandModule.get_default();

    // Reactive bindings for all compositor state
    this.focusedMonitor = createBinding(this.hyprland, "focused-monitor", transformMonitor);
    this.workspaces = createBinding(this.hyprland, "workspaces", transformWorkspaces);
    // ... more bindings
  }
}
```

**Detection Strategy** (`utils/compositor/detector.ts`):

```typescript
async function detectCompositor(): Promise<CompositorAdapter> {
  const adapterFactories = [
    async () => { /* Try River first */ },
    async () => { /* Try Hyprland second */ },
  ];
  // Returns first available adapter
}
```

#### 3. Configuration Management

**Reactive Options System**

```typescript
// options.ts - Full configuration
const options = initializeConfig(`${GLib.get_user_config_dir()}/ags/config.json`, {
  "bar.position": defineOption("top"),
  "bar.style": defineOption("expanded"),
  "notification-center.max-notifications": defineOption(4),
  // ... 50+ options
});
```

**Key Features:**

- **Caching:** Options with `useCache: true` persist across sessions
- **Auto-save:** Changes automatically written to JSON
- **Reactive:** UI components update automatically via bindings
- **Type Safety:** Full TypeScript inference from option definitions

### Hyprland-Exclusive Development Strategy

#### Phase 1: Hyprland-Only Features

For initial development targeting only Hyprland:

**Direct Hyprland Usage:**

```typescript
// Skip abstraction layer initially
import { AstalHyprland } from "gi://AstalHyprland";

const hyprland = AstalHyprland.get_default();
// Direct dispatch calls
hyprland.dispatch("workspace", "1");
```

**Workspace Implementation** (`widgets/bar/modules/Workspaces.tsx`):

```typescript
// Current implementation uses compositor abstraction
function HyprlandWorkspaces() {
  const workspaces = compositor.workspaces;
  // But could be simplified for Hyprland-only
}
```

**Configuration Focus:**

- Use existing options system for feature flags
- Add Hyprland-specific options: `"hyprland.gaps": defineOption(5)`

### Extension Strategies for Multi-Compositor Support

#### Phase 2: Modular Abstraction Introduction

1. **Interface-First Refactoring**

```typescript
// Create interfaces before implementations
export interface WorkspaceManager {
  getWorkspaces(): Accessor<Workspace[]>;
  focusWorkspace(id: number): void;
  createWorkspace?(): void;
  // Hyprland-specific methods as optional
  dispatch?(command: string, args?: string[]): void;
}
```

2. **Adapter Pattern Implementation**

```typescript
// utils/compositor/adapters/
export class HyprlandWorkspaceAdapter implements WorkspaceManager {
  private hyprland = AstalHyprland.get_default();

  getWorkspaces() {
    return createBinding(this.hyprland, "workspaces", transformWorkspaces);
  }

  focusWorkspace(id: number) {
    this.hyprland.dispatch("workspace", id.toString());
  }

  // Hyprland-specific features
  dispatch(command: string, args?: string[]) {
    this.hyprland.dispatch(command, ...(args || []));
  }
}
```

3. **Sway Extension Strategy**

```typescript
// utils/compositor/sway.ts
export class SwayAdapter implements CompositorAdapter {
  private sway = await getSwayConnection();

  async isAvailable(): Promise<boolean> {
    try {
      await this.sway.connect();
      return true;
    } catch {
      return false;
    }
  }

  focusWorkspace(id: string | number): void {
    this.sway.run_command(`workspace ${id}`);
  }
}
```

#### Phase 3: Wayland Generic Fallback

**WLRoots Protocol Integration**

```typescript
// utils/compositor/wayland.ts
export class WaylandAdapter implements CompositorAdapter {
  private display = Gdk.Display.get_default();

  // Basic monitor/workspace detection via Gdk
  get monitors() {
    return createBinding(this.display, "monitors", transformGdkMonitors);
  }

  // Limited functionality without compositor-specific IPC
  focusWorkspace(id: string | number): void {
    console.warn("Generic Wayland adapter: workspace focusing not supported");
  }
}
```

### Refactoring Points & Migration Strategy

1. **Component-Level Abstraction**

```typescript
// Before: Direct compositor usage
function WorkspacesWidget() {
  const workspaces = compositor.workspaces;
  // Hyprland-specific rendering
}

// After: Adapter injection
function WorkspacesWidget({ adapter }: { adapter: WorkspaceManager }) {
  const workspaces = adapter.getWorkspaces();
  // Generic rendering with adapter-specific features
}
```

2. **Feature Detection Pattern**

```typescript
// utils/compositor/capabilities.ts
export interface CompositorCapabilities {
  supportsWorkspaces: boolean;
  supportsFloating: boolean;
  supportsIPC: boolean;
  customFeatures: Record<string, boolean>;
}

const HYPRLAND_CAPABILITIES: CompositorCapabilities = {
  supportsWorkspaces: true,
  supportsFloating: true,
  supportsIPC: true,
  customFeatures: {
    gaps: true,
    animations: true,
    monitors: true,
  }
};
```

3. **Progressive Enhancement**

```typescript
function AdvancedWorkspaces({ adapter }: { adapter: WorkspaceManager }) {
  const capabilities = getCompositorCapabilities(adapter.name);

  return (
    <box>
      {/* Basic functionality for all compositors */}
      <BasicWorkspaceList adapter={adapter} />

      {/* Enhanced features only for capable compositors */}
      {capabilities.customFeatures.gaps && <GapsControls adapter={adapter} />}
      {capabilities.supportsIPC && <WorkspaceRules adapter={adapter} />}
    </box>
  );
}
```


This approach provides a clear migration path while maintaining backward compatibility and allowing for progressive enhancement of features based on compositor capabilities.

so our workspace implementations does not need to import `Bind`.

Also be open, do reaseach and get me a code that works. Also you can give me some online resources that would help me understand this better. all of this. Something i can refer to to understand if i hit a wall. I wanted to like fully rely on your for the backend so i can put some creativity into the frontend. but it looks like  i need to be proactive and do some researches. Which is slowing down development. and it's time consuming. we're still on building a good base phase..... so i need to move fast.
