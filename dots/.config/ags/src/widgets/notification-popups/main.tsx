import { Astal, Gtk } from "ags/gtk4";
import Notifd from "gi://AstalNotifd";
import { createBinding, createComputed, For } from "ags";
import { LiveNotification } from "./modules/LiveNotification";

export default function NotificationPopups() {
  const notifd = Notifd.get_default();
  const { TOP, RIGHT } = Astal.WindowAnchor;

  const notifications = createBinding(notifd, "notifications");
  const isDndMode = createBinding(notifd, "dontDisturb");

  const shouldShowWindow = createComputed(
    [notifications, isDndMode],
    (notifs, dndEnabled) => {
      // Hide window completely when DND is on or no notifications
      return !dndEnabled && notifs.length > 0;
    }
  );

  return (
    <window
      name="notification-popups"
      namespace="notification-popups"
      anchor={TOP | RIGHT}
      visible={shouldShowWindow}
      cssClasses={["notification-popups-window"]}
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.IGNORE}
    >
      <box
        orientation={Gtk.Orientation.VERTICAL}
        cssClasses={["notification-popups"]}
        spacing={8}
      >
        <For each={notifications}>
          {(notification) => <LiveNotification notification={notification} />}
        </For>
      </box>
    </window>
  );
}