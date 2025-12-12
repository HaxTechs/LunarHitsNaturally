import { Gtk } from "ags/gtk4";

/**
 * ClipboardPage - Clipboard history manager
 */
export function ClipboardPage() {
  return (
    <box
      cssClasses={["clipboard-page", "page"]}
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
          label="📋" 
        />
        <label 
          cssClasses={["placeholder-title"]}
          label="Clipboard Manager" 
        />
        <label 
          cssClasses={["placeholder-hint"]}
          label="View and search clipboard history" 
        />
      </box>
    </box>
  );
}