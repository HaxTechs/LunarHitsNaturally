import { Gtk } from "ags/gtk4";

/**
 * SettingsPage - Placeholder for settings configuration
 */
export function SettingsPage() {
  return (
    <box
      cssClasses={["settings-page", "page", "placeholder-page"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={24}
      vexpand
      hexpand
      halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
    >
      {/* Icon */}
      <label 
        cssClasses={["placeholder-icon"]} 
        label="⚙️"
      />
      
      {/* Title */}
      <label 
        cssClasses={["placeholder-title"]} 
        label="Settings"
      />
      
      {/* Description */}
      <label 
        cssClasses={["placeholder-description"]} 
        label="Configuration and preferences coming soon"
        wrap
      />
      
      {/* WIP Badge */}
      <box cssClasses={["wip-badge"]}>
        <label label="🚧 Work in Progress" />
      </box>
    </box>
  );
}
