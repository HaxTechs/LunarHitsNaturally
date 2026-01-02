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


export default function Bar(gdkmonitor: Gdk.Monitor) {
  let win: Astal.Window;
  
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
        {/* Left section - System Monitoring */}
        <box
          $type="start" 
          cssClasses={["bar-section", "bar-left"]} 
          halign={Gtk.Align.START}
          spacing={4}
        >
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
          <Time format="%I:%M %p" />
          <SystemMenuButton/>
          <NotificationBell />
        </box>
      </centerbox>
    </window>
  );
}