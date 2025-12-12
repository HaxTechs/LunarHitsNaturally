import { Gtk } from "ags/gtk4";

/**
 * SettingsPage - Lunar settings UI
 */
export function SettingsPage() {
  return (
    <box
      cssClasses={["settings-page", "page"]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
      hexpand
    >
      <box
        cssClasses={["page-placeholder"]}
        vexpand
        hexpand
        halign={Gtk.Align.CENTER}
        valign={Gtk.Align.CENTER}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={12}
      >
        <label 
          cssClasses={["placeholder-icon"]}
          label="⚙️" 
        />
        <label 
          cssClasses={["placeholder-title"]}
          label="Settings" 
        />
        <label 
          cssClasses={["placeholder-hint"]}
          label="Configure Lunar appearance and behavior" 
        />
      </box>
    </box>
  );
}

