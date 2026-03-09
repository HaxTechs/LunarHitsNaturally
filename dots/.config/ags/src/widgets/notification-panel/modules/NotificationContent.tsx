import { Gtk } from "ags/gtk4";
import { createBinding, createComputed } from "ags";
import Notifd from "gi://AstalNotifd";
import { notificationManager } from "../../../utils/notifd";
import { NotificationList } from "./NotificationList";
import {
  clearNotificationPanelAppFilter,
  selectedAppFilter,
} from "../state";

export function NotificationContent() {
  const notifd = Notifd.get_default();
  const isDndMode = createBinding(notifd, "dontDisturb");
  const filteredNotifications = createComputed(() => {
    const filter = selectedAppFilter();
    const notifications = notificationManager.activeNotifications();
    if (!filter) return notifications;
    return notifications.filter((notification) => notification.appName === filter);
  });

  const filteredUnreadCount = createComputed(
    () => filteredNotifications().filter((notification) => !notification.seen).length,
  );

  const hasFilteredNotifications = filteredNotifications.as(
    (notifications) => notifications.length > 0,
  );

  const panelTitle = createComputed(() => {
    const filter = selectedAppFilter();
    return filter ? `${filter} notifications` : "Notifications";
  });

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
        <button
          cssClasses={["back-button"]}
          visible={selectedAppFilter.as((filter) => filter !== null)}
          onClicked={() => clearNotificationPanelAppFilter()}
          tooltipText="Show all notifications"
        >
          <image iconName="go-previous-symbolic" pixelSize={16} />
        </button>

        <label
          label={panelTitle}
          cssClasses={["notification-title"]}
          halign={Gtk.Align.START}
          hexpand
        />

        {/* Unread Badge */}
        <box
          cssClasses={["unread-badge"]}
          visible={filteredUnreadCount.as((count) => count > 0)}
        >
          <label
            label={filteredUnreadCount.as((count) => count.toString())}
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
      <NotificationList appFilter={selectedAppFilter} />

      {/* Footer Actions */}
      <box
        cssClasses={["notification-footer"]}
        visible={hasFilteredNotifications}
        spacing={8}
      >
        <button
          cssClasses={["footer-button"]}
          halign={Gtk.Align.START}
          onClicked={() => {
            filteredNotifications()
              .forEach((notification) =>
                notificationManager.dismissNotification(notification.id),
              );
          }}
          tooltipText="Clear notifications in this view"
          hexpand
        >
          <box spacing={8}>
            <image iconName="edit-clear-all-symbolic" pixelSize={16} />
            <label
              label={selectedAppFilter.as((filter) =>
                filter ? "Clear App" : "Clear All",
              )}
            />
          </box>
        </button>

        <button
          cssClasses={["footer-button"]}
          halign={Gtk.Align.END}
          visible={filteredUnreadCount.as((count) => count > 0)}
          onClicked={() => {
            filteredNotifications().forEach((notification) => {
              notificationManager.markAsSeen(notification.id);
            });
          }}
          tooltipText="Mark visible notifications as read"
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
