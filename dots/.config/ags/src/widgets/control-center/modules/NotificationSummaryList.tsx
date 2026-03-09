import { Gtk } from "ags/gtk4";
import { createComputed, For } from "ags";
import type { StoredNotification } from "../../../utils/notifd";
import { notificationManager } from "../../../utils/notifd";
import { openNotificationPanel } from "../../notification-panel/main";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";

interface NotificationAppGroup {
  appName: string;
  appIcon: string;
  latestTime: number;
  count: number;
  notifications: StoredNotification[];
}

function formatAppTime(timestamp: number): string {
  const date = new Date(timestamp);
  const hh = date.getHours().toString().padStart(2, "0");
  const mm = date.getMinutes().toString().padStart(2, "0");
  return `${hh}:${mm}`;
}

function resolveIcon(notification: StoredNotification): string {
  return (
    notification.appIcon ||
    notification.desktopEntry ||
    "application-x-executable-symbolic"
  );
}

export function NotificationSummaryList() {
  const HINT = "Notifications";
  const groupedNotifications = createComputed(() => {
    const groups = new Map<string, NotificationAppGroup>();
    const notifications = notificationManager.activeNotifications();

    for (const notification of notifications) {
      const group = groups.get(notification.appName);
      if (!group) {
        groups.set(notification.appName, {
          appName: notification.appName,
          appIcon: resolveIcon(notification),
          latestTime: notification.time,
          count: 1,
          notifications: [notification],
        });
        continue;
      }

      group.count += 1;
      group.notifications.push(notification);
      if (notification.time > group.latestTime) {
        group.latestTime = notification.time;
        group.appIcon = resolveIcon(notification);
      }
    }

    return Array.from(groups.values()).sort((a, b) => b.latestTime - a.latestTime);
  });

  const hasGroupedNotifications = groupedNotifications.as(
    (groups) => groups.length > 0,
  );

  return (
    <box
      cssClasses={["qs-notification-summary"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={6}
    >
      <Gtk.EventControllerMotion
        onEnter={() => setActionHoverHint(HINT)}
        onLeave={() => clearActionHoverHint(HINT)}
      />
      <box cssClasses={["qs-notification-header"]} spacing={8}>
        <label
          label="Notifications"
          cssClasses={["qs-notification-title"]}
          hexpand
          xalign={0}
        />
        <button
          cssClasses={["qs-notification-clear-all"]}
          visible={hasGroupedNotifications}
          onClicked={() => notificationManager.clearAllNotifications()}
        >
          <label label="Clear" />
        </button>
      </box>

      <box
        cssClasses={["qs-notification-empty"]}
        visible={hasGroupedNotifications.as((has) => !has)}
      >
        <label label="No notifications" xalign={0} />
      </box>

      <scrolledwindow
        visible={hasGroupedNotifications}
        minContentHeight={140}
        maxContentHeight={180}
      >
        <box orientation={Gtk.Orientation.VERTICAL} spacing={4}>
          <For each={groupedNotifications}>
            {(group) => (
              <box cssClasses={["qs-notification-row"]} spacing={8}>
                <image
                  cssClasses={["qs-notification-app-icon"]}
                  iconName={group.appIcon}
                  pixelSize={16}
                />
                <label
                  label={group.appName}
                  cssClasses={["qs-notification-app-name"]}
                  xalign={0}
                  hexpand
                />

                <label
                  label={formatAppTime(group.latestTime)}
                  cssClasses={["qs-notification-time"]}
                />

                <button
                  cssClasses={["qs-notification-clear-app"]}
                  onClicked={() => {
                    group.notifications.forEach((notification) => {
                      notificationManager.dismissNotification(notification.id);
                    });
                  }}
                >
                  <image 
                  iconName={'process-stop'}
                  pixelSize={12}
                  cssClasses={['clear-icon']}
                  />
                </button>

                <box cssClasses={["qs-notification-count"]}>
                  <label label={group.count.toString()} />
                </box>

                <button
                  cssClasses={["qs-notification-open-app"]}
                  onClicked={() => openNotificationPanel(group.appName)}
                >
                  <image 
                   iconName={'arrow-symbolic'}
                   pixelSize={12}
                  />
                </button>
              </box>
            )}
          </For>
        </box>
      </scrolledwindow>
    </box>
  );
}
