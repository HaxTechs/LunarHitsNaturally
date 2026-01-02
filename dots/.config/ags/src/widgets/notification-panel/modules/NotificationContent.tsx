import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Notifd from "gi://AstalNotifd";
import { notificationManager } from "../../../utils/notifd";
import { NotificationList } from "./NotificationList";

export function NotificationContent() {
  const notifd = Notifd.get_default();
  const isDndMode = createBinding(notifd, "dontDisturb");

  const { hasNotifications, unreadCount, limitedActiveNotifications } =
    notificationManager;

  const toggleDndMode = () => {
    const currentDnd = notifd.get_dont_disturb();
    notifd.set_dont_disturb(!currentDnd);
  };

  return (
    <box
      cssClasses={["notification-panel-content"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={8}
    >
      {/* Header */}
      <box cssClasses={["notification-header"]} spacing={12}>
        <label
          label="Notifications"
          cssClasses={["notification-title"]}
          halign={Gtk.Align.START}
          hexpand
        />

        {/* Unread Badge */}
        <box
          cssClasses={["unread-badge"]}
          visible={unreadCount((count) => count > 0)}
        >
          <label
            label={unreadCount((count) => count.toString())}
            cssClasses={["unread-count"]}
          />
        </box>

        {/* DND Toggle */}
        <button
          cssClasses={isDndMode.as((dnd) =>
            dnd
              ? ["dnd-toggle", "active"]
              : ["dnd-toggle"]
          )}
          onClicked={toggleDndMode}
          tooltipText={isDndMode.as((dnd) =>
            dnd ? "Disable Do Not Disturb" : "Enable Do Not Disturb"
          )}
        >
          <image
            iconName={isDndMode.as((dnd) =>
              dnd
                ? "notifications-disabled-symbolic"
                : "preferences-system-notifications-symbolic"
            )}
            pixelSize={18}
          />
        </button>
      </box>

      {/* Separator */}
      <Gtk.Separator cssClasses={["panel-separator"]} />

      {/* Notification List */}
      <NotificationList />

      {/* Footer Actions */}
      <box
        cssClasses={["notification-footer"]}
        visible={hasNotifications}
        spacing={8}
      >
        <button
          cssClasses={["footer-button"]}
          halign={Gtk.Align.START}
          onClicked={() => {
            notificationManager.clearAllNotifications();
          }}
          tooltipText="Clear all notifications"
          hexpand
        >
          <box spacing={8}>
            <image iconName="edit-clear-all-symbolic" pixelSize={16} />
            <label label="Clear All" />
          </box>
        </button>

        <button
          cssClasses={["footer-button"]}
          halign={Gtk.Align.END}
          visible={unreadCount((count) => count > 0)}
          onClicked={() => {
            limitedActiveNotifications
              .get()
              .forEach((n) => notificationManager.markAsSeen(n.id));
          }}
          tooltipText="Mark all as read"
        >
          <box spacing={8}>
            <image iconName="object-select-symbolic" pixelSize={16} />
            <label label="Mark Read" />
          </box>
        </button>
      </box>
    </box>
  );
}