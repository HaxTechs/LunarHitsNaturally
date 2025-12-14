import { Gtk } from "ags/gtk4";
/**
 * ConfigPage - Placeholder for configuration files
 */
export function ConfigPage() {
  return (
    <box
      cssClasses={["config-page", "page", "placeholder-page"]}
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
        label="📝"
      />
      
      {/* Title */}
      <label 
        cssClasses={["placeholder-title"]} 
        label="Config Editor"
      />
      
      {/* Description */}
      <label 
        cssClasses={["placeholder-description"]} 
        label="Edit Hyprland and system configs coming soon"
        wrap
      />
      
      {/* WIP Badge */}
      <box cssClasses={["wip-badge"]}>
        <label label="🚧 Work in Progress" />
      </box>
    </box>
  );
}