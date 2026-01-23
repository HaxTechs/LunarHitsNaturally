import { Gtk } from "ags/gtk4";
import { SettingsMain } from "./settings/main";


export function SettingsPage() {
  return (
    <box
      cssClasses={["settings-page", "page"]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
      hexpand
    >
      <SettingsMain />
    </box>
  );
}