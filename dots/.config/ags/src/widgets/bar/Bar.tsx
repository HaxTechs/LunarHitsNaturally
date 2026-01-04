import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { Workspaces } from "./modules/Workspaces";
import { Time } from "./modules/time";
import { Cpu } from "./modules/Cpu";
import { Mem } from "./modules/Mem";
import { Net } from "./modules/Network";
import { SystemMenuButton } from "./modules/sysmenu";
import { onCleanup } from "ags";
import { NotificationBell } from "./modules/NotificationBell";
import { Clients } from "./modules/Clients";
import { SysTray } from "./modules/Systray";
import { getCompositor } from "../../utils/compositor/hyprland";


export default function Bar(gdkmonitor: Gdk.Monitor) {
  let win: Astal.Window;
  const compositor = getCompositor();
  
  onCleanup(() => {
    win.destroy();
  });

  return (
    <window
      $={(self) => (win = self)}
      visible
      name="bar"
      namespace="bar"
      cssClasses={["bar"]}
      gdkmonitor={gdkmonitor}
      exclusivity={Astal.Exclusivity.EXCLUSIVE}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.LEFT |
        Astal.WindowAnchor.RIGHT
      }
      application={app}
    >
      <centerbox cssClasses={["bar-container"]}>
        {/* Left section - Active App + System Monitoring */}
        <box
          $type="start" 
          cssClasses={["bar-section", "bar-left"]} 
          halign={Gtk.Align.START}
          spacing={8}
        >
          <Clients gdkmonitor={gdkmonitor} />
          <Cpu />
          <Mem />
          <Net />
        </box>

        {/* Center section - Workspaces */}
        <box
          $type="center" 
          cssClasses={["bar-section", "bar-center"]} 
          halign={Gtk.Align.CENTER}
        >
          <Workspaces />
        </box>

        {/* Right section - Time + System Menu */}
        <box
          $type="end" 
          cssClasses={["bar-section", "bar-right"]} 
          halign={Gtk.Align.END} 
          spacing={8}
        >
          <SysTray/>
          <Time format="%I:%M %p" />
          <SystemMenuButton/>
          <NotificationBell />
        </box>
      </centerbox>
    </window>
  );
}