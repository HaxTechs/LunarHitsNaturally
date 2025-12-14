import { Gtk } from "ags/gtk4";
/**
 * AppsPage - Placeholder for application launcher
 */
export function AppsPage() {
  return (
    <box
      cssClasses={["apps-page", "page", "placeholder-page"]}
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
        label="🚀"
      />
      
      {/* Title */}
      <label 
        cssClasses={["placeholder-title"]} 
        label="App Launcher"
      />
      
      {/* Description */}
      <label 
        cssClasses={["placeholder-description"]} 
        label="Application launcher and grid view coming soon"
        wrap
      />
      
      {/* WIP Badge */}
      <box cssClasses={["wip-badge"]}>
        <label label="🚧 Work in Progress" />
      </box>
    </box>
  );
}

