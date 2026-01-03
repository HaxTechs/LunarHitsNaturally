// Icon.tsx
import { Gtk } from "ags/gtk4";
import Gdk from "gi://Gdk";
import GLib from "gi://GLib";

export function isIcon(icon?: string | null) {
  if (!icon) return false;
  const iconTheme = Gtk.IconTheme.get_for_display(Gdk.Display.get_default()!);
  return iconTheme.has_icon(icon);
}

export function fileExists(path: string) {
  return GLib.file_test(path, GLib.FileTest.EXISTS);
}

export function NotificationIcon(notification: any) {
  if (notification.image && fileExists(notification.image)) {
    return <image file={notification.image} cssClasses={["notification-image"]} pixelSize={48}/>;
  }
  
  if (notification.image && isIcon(notification.image)) {
    return <image iconName={notification.image} pixelSize={48} />;
  }
  
  if (notification.appIcon || isIcon(notification.desktopEntry)) {
    return (
      <image
        iconName={notification.appIcon || notification.desktopEntry}
        pixelSize={38}
      />
    );
  }
  
  return null;
}