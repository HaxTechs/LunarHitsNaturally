import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { Workspaces } from "./modules/Workspaces";
import { Time } from "./modules/time";
import { Cpu } from "./modules/Cpu";
import { Mem } from "./modules/Mem";
import { Net } from "./modules/Network";
import { onCleanup } from "ags";

/**
 * Lunar Bar - Top status bar
 */
export default function Bar(gdkmonitor: Gdk.Monitor) {
  let win: Astal.Window;
  
  onCleanup(() => {
    win.destroy();
  });

  return (
    <window
      $={(self) => (win = self)}
      visible={true}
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
      <box cssClasses={["bar-container"]} hexpand>
        {/* Left section - System Monitoring */}
        <box 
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
          cssClasses={["bar-section", "bar-center"]} 
          halign={Gtk.Align.CENTER} 
          hexpand
        >
          <Workspaces />
        </box>

        {/* Right section - Clock */}
        <box 
          cssClasses={["bar-section", "bar-right"]} 
          halign={Gtk.Align.END} 
          spacing={8}
        >
          <Time format="%I:%M %p" />
        </box>
      </box>
    </window>
  );
}