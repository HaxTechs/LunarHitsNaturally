import { Astal, Gtk, Gdk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { Workspaces } from "./modules/Workspaces";
import { Clock } from "./modules/Clock";
import { SystemTray } from "./modules/SystemTray";
import { SystemInfo } from "./modules/SystemInfo";

export function Bar(gdkmonitor: Gdk.Monitor) {
  const { TOP, LEFT, RIGHT } = Astal.WindowAnchor;

  return (
    <window
      className="bar"
      name={`bar-${gdkmonitor.get_connector()}`}
      namespace="lunar"
      gdkmonitor={gdkmonitor}
      exclusivity={Astal.Exclusivity.EXCLUSIVE}
      anchor={TOP | LEFT | RIGHT}
      application={app}
      visible={true}
    >
      <centerbox className="bar-centerbox">
        {/* Left Section */}
        <box className="bar-section bar-left" halign={Gtk.Align.START} hexpand={true}>
          <Workspaces />
        </box>

        {/* Center Section */}
        <box className="bar-section bar-center" halign={Gtk.Align.CENTER}>
          <Clock />
        </box>

        {/* Right Section */}
        <box className="bar-section bar-right" halign={Gtk.Align.END} hexpand={true} spacing={8}>
          <SystemTray />
          <SystemInfo />
        </box>
      </centerbox>
    </window>
  );
}