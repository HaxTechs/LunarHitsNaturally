import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createBinding } from "ags";
import { Workspaces } from "./modules/Workspaces";
import { Time } from "./modules/time";
import { Cpu } from "./modules/Cpu";
import { Mem } from "./modules/Mem";
import { Net } from "./modules/Network";
import { Clients } from "./modules/Clients";
import { SysTray } from "./modules/Systray";
import { Media } from "./modules/media";
import { QuickActions } from "./modules/quickAction";
import { CavaDraw } from "../media/modules/cava";

export default function Bar(gdkmonitor: Gdk.Monitor) {

  // Prepare for different bar styles (e.g., floating, full-width, etc.)
  const barStyle = "floating"; 

  return (
    <window
      visible
      name={`bar-${gdkmonitor.get_connector()}`}
      namespace="bar"
      cssClasses={["bar", `bar-style-${barStyle}`]}
      gdkmonitor={gdkmonitor}
      exclusivity={Astal.Exclusivity.EXCLUSIVE}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.LEFT |
        Astal.WindowAnchor.RIGHT
      }
      // Dynamic margins: if floating, add a gap from the top/sides
      marginTop={barStyle === "floating" ? 4 : 0}
      marginLeft={barStyle === "floating" ? 8 : 0}
      marginRight={barStyle === "floating" ? 8 : 0}
      application={app}
    >
  
      <overlay>
        {/* initial Cava integration  */}
        <box 
        $type="overlay" 
        canTarget={false} 
        visible={true}
        cssClasses={["bar-cava-overlay"]}
        overflow={Gtk.Overflow.HIDDEN}
        >
       <CavaDraw
          hexpand
          vexpand
          style="catmull_rom" // TODO: Connect to options
        /> 
        </box>

          <centerbox cssClasses={["bar-container"]}>
          <box $type="start" cssClasses={["bar-left"]} halign={Gtk.Align.START} spacing={8}>
            <Clients gdkmonitor={gdkmonitor} />
            <Cpu />
            <Mem />
            <Net />
          </box>

          <box 
          $type="center" 
          cssClasses={["bar-center"]} 
          halign={Gtk.Align.CENTER}
          spacing={12}
          >
            <Workspaces />
            <Media />
          </box>

          <box 
          $type="end" 
          cssClasses={["bar-right"]} 
          halign={Gtk.Align.END} 
          spacing={8}
          >
            <SysTray />
            <Time format="%I:%M %p" />
            <QuickActions />
          </box>
        </centerbox>
      </overlay>
    </window>
  );
}