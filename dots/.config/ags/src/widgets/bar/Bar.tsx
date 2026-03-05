import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createBinding, createComputed, For } from "ags";
import { Workspaces } from "./modules/Workspaces";
import { Time } from "./modules/time";
import { Cpu } from "./modules/Cpu";
import { Mem } from "./modules/Mem";
import { Net } from "./modules/Network";
import { Clients } from "./modules/Clients";
import { SysTray } from "./modules/Systray";
import { Media } from "./modules/media";
import { QuickActions } from "./modules/quickAction";
import { BatteryModule } from "./modules/Battery";
import { CavaDraw } from "../media/modules/cava";
import options from "../../services/settings";

function getMonitorId(gdkmonitor: Gdk.Monitor): string {
  const connector = gdkmonitor.get_connector();
  if (connector) return connector;

  const geometry = gdkmonitor.get_geometry();
  return `${geometry.x}-${geometry.y}-${geometry.width}x${geometry.height}`;
}

function BarWindow({ gdkmonitor }: { gdkmonitor: Gdk.Monitor }) {
  const { TOP, LEFT, RIGHT, BOTTOM } = Astal.WindowAnchor;

  // NEW createComputed syntax (producer version)
  const marginTop = createComputed(() => {
    const style = options["bar.style"]();
    const position = options["bar.position"]();
    const customMargin = options["bar.margins.top"]();
    
    if (style === "expanded") return 0;
    return position === "top" ? customMargin : 0;
  });

  const marginBottom = createComputed(() => {
    const style = options["bar.style"]();
    const position = options["bar.position"]();
    const customMargin = options["bar.margins.bottom"]();
    
    if (style === "expanded") return 0;
    return position === "bottom" ? customMargin : 0;
  });

  const horizontalMarginLeft = createComputed(() => {
    const style = options["bar.style"]();
    const customMargin = options["bar.margins.left"]();
    return style === "floating" ? customMargin : 0;
  });

  const horizontalMarginRight = createComputed(() => {
    const style = options["bar.style"]();
    const customMargin = options["bar.margins.right"]();
    return style === "floating" ? customMargin : 0;
  });

  // Anchor computation
  const anchor = createComputed(() => {
    const position = options["bar.position"]();
    switch (position) {
      case "top":
        return TOP | LEFT | RIGHT;
      case "bottom":
        return BOTTOM | LEFT | RIGHT;
      default:
        return TOP | LEFT | RIGHT;
    }
  });

  // CSS classes
  const cssClasses = createComputed(() => {
    const style = options["bar.style"]();
    return ["bar", `bar-style-${style}`];
  });

  return (
    <window
      visible
      name={`bar-${getMonitorId(gdkmonitor)}`}
      namespace="bar"
      cssClasses={cssClasses}
      gdkmonitor={gdkmonitor}
      exclusivity={Astal.Exclusivity.EXCLUSIVE}
      anchor={anchor}
      marginTop={marginTop}
      marginLeft={horizontalMarginLeft}
      marginRight={horizontalMarginRight}
      marginBottom={marginBottom}
      application={app}
    >
      <overlay>
        {/* Cava Visualizer */}
        <box
          $type="overlay"
          canTarget={false}
          visible={options["bar.cava.enabled"]}
          cssClasses={["bar-cava-overlay"]}
          overflow={Gtk.Overflow.HIDDEN}
        >
          <CavaDraw 
            hexpand 
            vexpand 
            style={options["bar.cava.style"]} 
          />
        </box>

        <centerbox cssClasses={["bar-container"]}>
          {/* Left Section */}
          <box
            $type="start"
            cssClasses={["bar-left"]}
            halign={Gtk.Align.START}
            spacing={8}
          >
            <box visible={options["bar.modules.clients.enabled"]}>
              <Clients gdkmonitor={gdkmonitor} />
            </box>
            <box visible={options["bar.modules.cpu.enabled"]}>
              <Cpu />
            </box>
            <box visible={options["bar.modules.mem.enabled"]}>
              <Mem />
            </box>
            <box visible={options["bar.modules.net.enabled"]}>
              <Net />
            </box>
          </box>

          {/* Center Section */}
          <box
            $type="center"
            cssClasses={["bar-center"]}
            halign={Gtk.Align.CENTER}
            spacing={12}
          >
            <BatteryModule />
            <box visible={options["bar.modules.workspaces.enabled"]}>
              <Workspaces />
            </box>
            <box visible={options["bar.modules.media.enabled"]}>
              <Media gdkmonitor={gdkmonitor} />
            </box>
          </box>

          {/* Right Section */}
          <box
            $type="end"
            cssClasses={["bar-right"]}
            halign={Gtk.Align.END}
            spacing={8}
          >
            <box visible={options["bar.modules.systray.enabled"]}>
              <SysTray />
            </box>
            <box visible={options["bar.modules.time.enabled"]}>
              <Time format="%I:%M %p" />
            </box>
            <QuickActions />
          </box>
        </centerbox>
      </overlay>
    </window>
  );
}

export default function Bar() {
  const monitors = createBinding(app, "monitors");

  return (
    <For each={monitors} cleanup={(win) => (win as Gtk.Window).destroy()}>
      {(monitor) => <BarWindow gdkmonitor={monitor} />}
    </For>
  );
}
