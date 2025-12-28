import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { Workspaces } from "./modules/Workspaces";
import { Time } from "./modules/time";
import { Cpu } from "./modules/Cpu";
import { Mem } from "./modules/Mem";
import { Net } from "./modules/Network";
import { onCleanup } from "ags";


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
          <label label={"TEST (Left)"} />
          {/* new suff will be here  */}
          <box hexpand />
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

        {/* Right section - Clock */}
        <box
          $type="end" 
          cssClasses={["bar-section", "bar-right"]} 
          halign={Gtk.Align.END} 
          spacing={8}
        >
          <Time format="%I:%M %p" />

        <box hexpand />
        {/* new suff will be here  */}
          <label label={"TEST (Right)"} />
        </box>

      </centerbox>
    </window>
  );
}