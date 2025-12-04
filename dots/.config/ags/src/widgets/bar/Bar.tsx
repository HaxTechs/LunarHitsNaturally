import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { Workspaces } from "./modules/Workspaces";
import { getWallpaperCoordinator } from "../../services/wallpaper";

export default function Bar(gdkmonitor: Gdk.Monitor) {
  const coordinator = getWallpaperCoordinator();

  return (
    <window
      visible={true}
      name="bar"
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
        {/* Left section */}
        <box cssClasses={["bar-section", "bar-left"]} halign={Gtk.Align.START}>
          
        </box>

        {/* Center section */}
        <box cssClasses={["bar-section", "bar-center"]} halign={Gtk.Align.CENTER} hexpand>
          <Workspaces />
        </box>

        {/* Right section */}
        <box cssClasses={["bar-section", "bar-right"]} halign={Gtk.Align.END} spacing={8}>
          {/* Wallpaper picker button */}
          <button
            cssClasses={["bar-button", "wallpaper-button"]}
            onClicked={() => {
              console.log("🖼️ Wallpaper button clicked");
              coordinator.toggle();
            }}
            tooltipText="Wallpaper Picker (Super+W)"
          >
            <label label="🖼️" />
          </button>

          {/* Placeholder for time */}
          <label label="06:37" cssClasses={["bar-time"]} />
        </box>
      </box>
    </window>
  );
}