import { Gtk } from "ags/gtk4";
import { createState, For } from "ags";
import { notificationManager } from "../../../utils/notifd";
import { BaseNotification } from "../../notifications/modules/Notification";

export function NotificationList() {
  const [_hoveredId, setHoveredId] = createState<number | null>(null);

  const {
    newNotifications,
    readNotifications,
    hasNotifications,
    hasNewNotifications,
    hasReadNotifications,
    moreNotificationsInfo,
  } = notificationManager;

  return (
    <box
      cssClasses={["notification-list-container"]}
      orientation={Gtk.Orientation.VERTICAL}
    >
      {/* Empty State */}
      <box
        cssClasses={["empty-state"]}
        visible={hasNotifications((has) => !has)}
      >
        <box
          orientation={Gtk.Orientation.VERTICAL}
          spacing={12}
          valign={Gtk.Align.CENTER}
          halign={Gtk.Align.CENTER}
          vexpand
        >
          <image
            iconName="preferences-system-notifications-symbolic"
            pixelSize={64}
            cssClasses={["empty-icon"]}
          />
          <label
            label="No Notifications"
            cssClasses={["empty-title"]}
          />
          <label
            label="You're all caught up!"
            cssClasses={["empty-subtitle"]}
          />
        </box>
      </box>

      {/* Scrollable Notification List */}
      <scrolledwindow
        cssClasses={["notification-scrolled"]}
        visible={hasNotifications}
        vexpand
        // hscroll={Gtk.PolicyType.NEVER}
        // vscroll={Gtk.PolicyType.AUTOMATIC}
        minContentHeight={100}
        maxContentHeight={500}
      >
        <box orientation={Gtk.Orientation.VERTICAL} spacing={8}>
          {/* New Notifications Section */}
          <box
            orientation={Gtk.Orientation.VERTICAL}
            visible={hasNewNotifications}
            spacing={6}
          >
            <label
              label="New"
              cssClasses={["section-label"]}
              halign={Gtk.Align.START}
            />
            <For each={newNotifications}>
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
                  onHover={() => setHoveredId(notification.id)}
                  onHoverLost={() => setHoveredId(null)}
                  maxWidth={360}
                  cssClasses={["panel-notification", "notification-new"]}
                />
              )}
            </For>
          </box>

          {/* Read Notifications Section */}
          <box
            orientation={Gtk.Orientation.VERTICAL}
            visible={hasReadNotifications}
            spacing={6}
          >
            <label
              label="Earlier"
              cssClasses={["section-label"]}
              halign={Gtk.Align.START}
            />
            <For each={readNotifications}>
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
                  onHover={() => setHoveredId(notification.id)}
                  onHoverLost={() => setHoveredId(null)}
                  maxWidth={360}
                  cssClasses={["panel-notification", "notification-read"]}
                />
              )}
            </For>
          </box>

          {/* More Notifications Indicator */}
          <box
            cssClasses={["more-notifications"]}
            visible={moreNotificationsInfo((info) => info.hasMore)}
          >
            <label
              label={moreNotificationsInfo(
                (info) => `+${info.moreCount} more notifications`
              )}
              cssClasses={["more-text"]}
              halign={Gtk.Align.CENTER}
              hexpand
            />
          </box>
        </box>
      </scrolledwindow>
    </box>
  );
}