import { Gtk } from "ags/gtk4";

/**
 * ClipboardPage - Placeholder for clipboard history
 */
export function ClipboardPage() {
  return (
    <box
      cssClasses={["clipboard-page", "page", "placeholder-page"]}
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
        label="📋"
      />
      
      {/* Title */}
      <label 
        cssClasses={["placeholder-title"]} 
        label="Clipboard Manager"
      />
      
      {/* Description */}
      <label 
        cssClasses={["placeholder-description"]} 
        label="Clipboard history and management coming soon"
        wrap
      />
      
      {/* WIP Badge */}
      <box cssClasses={["wip-badge"]}>
        <label label="🚧 Work in Progress" />
      </box>
    </box>
  );
}

