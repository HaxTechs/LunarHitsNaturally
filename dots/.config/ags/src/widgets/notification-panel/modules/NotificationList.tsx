import { Gtk } from "ags/gtk4";
import { Accessor, createComputed, For } from "ags";
import { notificationManager } from "../../../utils/notifd";
import { BaseNotification } from "../../notifications/modules/Notification";

interface NotificationListProps {
  appFilter?: Accessor<string | null>;
}

export function NotificationList({ appFilter }: NotificationListProps = {}) {
  const filteredNotifications = createComputed(() => {
    const notifications = notificationManager.activeNotifications();
    const filter = appFilter ? appFilter() : null;

    if (!filter) {
      return notifications;
    }

    return notifications.filter((notification) => notification.appName === filter);
  });

  const hasFilteredNotifications = filteredNotifications.as(
    (notifications) => notifications.length > 0,
  );

  const emptyLabel = createComputed(() => {
    const filter = appFilter ? appFilter() : null;
    return filter ? `No notifications from ${filter}` : "No notifications";
  });

  return (
    <box
      cssClasses={["notification-list-container"]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
    >
      <box
        cssClasses={["noti-empty-state"]}
        visible={hasFilteredNotifications.as((has) => !has)}
        valign={Gtk.Align.CENTER}
        halign={Gtk.Align.CENTER}
      >
        <label label={emptyLabel} cssClasses={["empty-title"]} />
      </box>

      <scrolledwindow
        cssClasses={["notification-scrolled"]}
        visible={hasFilteredNotifications}
        vexpand
        minContentHeight={120}
        maxContentHeight={500}
      >
        <box orientation={Gtk.Orientation.VERTICAL} spacing={8}>
          <For each={filteredNotifications}>
            {(notification) => (
              <BaseNotification
                notification={notification}
                variant="stored"
                onAction={(id) => {
                  notificationManager.dismissNotification(id);
                }}
                onDismiss={(id) => {
                  notificationManager.dismissNotification(id);
                }}
                showDismissButton={true}
                maxWidth={360}
                cssClasses={["noti-card"]}
              />
            )}
          </For>
        </box>
      </scrolledwindow>
    </box>
  );
}
