import { Gtk } from "ags/gtk4";
import { createBinding, createComputed } from "ags";
import Notifd from "gi://AstalNotifd";
import { notificationManager } from "../../../utils/notifd";
import { toggleNotificationPanel } from "../../notification-panel/main";

export function NotificationBell() {
  const notifd = Notifd.get_default();
  const isDndMode = createBinding(notifd, "dontDisturb");
  const { unreadCount } = notificationManager;

  const bellIcon = createComputed (
    [isDndMode, unreadCount],
    (dnd, count) => {
      if (dnd) return "notifications-disabled-symbolic";
      if (count > 0) return "notifications-unread-symbolic";
      return "notifications-active-symbolic";
    }
  );

  return (
    <button
      cssClasses={["notification-bell-button"]}
      onClicked={() => toggleNotificationPanel()}
      tooltipText={unreadCount((count) => 
        count > 0 ? `${count} unread notifications` : "Notifications"
      )}
    >
      <box spacing={4}>
        <image iconName={bellIcon} pixelSize={16} cssClasses={["bell-icon"]} />
        {/* Badge */}
        <box
          cssClasses={["notification-badge"]}
          visible={unreadCount((count) => count > 0)}
        >
          <label
            label={unreadCount((count) => count.toString())}
            cssClasses={["badge-count"]}
          />
        </box>
      </box>
    </button>
  );
}