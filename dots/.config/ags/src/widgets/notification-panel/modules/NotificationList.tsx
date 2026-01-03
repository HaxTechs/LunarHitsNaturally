import { Gtk } from "ags/gtk4";
import Pango from "gi://Pango";
import { createState, For, createComputed } from "ags";
import { notificationManager } from "../../../utils/notifd";
import { BaseNotification } from "../../notifications/modules/Notification";

export function NotificationList() {
  const [_hoveredId, setHoveredId] = createState<number | null>(null);
  const [isExpanded, setIsExpanded] = createState(false);

  const {
    newNotifications,
    readNotifications,
    hasNotifications,
    hasNewNotifications,
    hasReadNotifications,
    moreNotificationsInfo,
  } = notificationManager;

  // Get total count for stack display
  const totalCount = createComputed(() => {
    const newCount = newNotifications.get().length;
    const readCount = readNotifications.get().length;
    return newCount + readCount;
  });

  // Get the top notification for stack preview
  const topNotification = createComputed(() => {
    const notifications = newNotifications.get();
    if (notifications.length > 0) {
      return notifications[0];
    }
    // Fallback to read notifications if no new ones
    const readNotifs = readNotifications.get();
    return readNotifs.length > 0 ? readNotifs[0] : null;
  });

  return (
    <box
      cssClasses={["notification-list-container"]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
    >
      {/* Empty State */}
      <box
        cssClasses={["noti-empty-state"]}
        visible={hasNotifications((has) => !has)}
        valign={Gtk.Align.CENTER}
        halign={Gtk.Align.CENTER}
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
            cssClasses={["noti-empty-icon"]}
          />
          <label label="No Notifications" cssClasses={["empty-title"]} />
          <label label="You're all caught up!" cssClasses={["empty-subtitle"]} />
        </box>
      </box>

      {/* Stacked/Expanded Notifications */}
      <box
        cssClasses={["notification-stack-wrapper"]}
        visible={hasNotifications((has) => has)}
        orientation={Gtk.Orientation.VERTICAL}
      >
        {/* STACKED VIEW - Shows when collapsed */}
        <box
          cssClasses={["notification-stack"]}
          visible={isExpanded.as((exp) => !exp)}
          orientation={Gtk.Orientation.VERTICAL}
          $={(self) => {
            // Click on stack to expand
            const clickController = new Gtk.GestureClick();
            clickController.connect("pressed", () => {
              setIsExpanded(true);
            });
            self.add_controller(clickController);
          }}
        >
          {/* Stack Background Layers (for depth effect) */}
          <box cssClasses={["stack-layer", "stack-layer-2"]} />
          <box cssClasses={["stack-layer", "stack-layer-3"]} />
          <box cssClasses={["stack-layer"]} />
          
          {/* Top Card with Count Badge */}
          <box cssClasses={["stack-top-card"]}>
            <box 
              cssClasses={["stacked-notification-preview"]}
              visible={topNotification.as((notif) => notif !== null)}
            >
              {/* Notification Preview Content */}
              <box cssClasses={["stack-preview-header"]}>
                <image
                  iconName={topNotification.as((notif) => 
                    notif?.appIcon || "application-x-executable-symbolic"
                  )}
                  pixelSize={35}
                  cssClasses={["stack-app-icon"]}
                />
                <box orientation={Gtk.Orientation.VERTICAL} hexpand>
                  <label
                    label={topNotification.as((notif) => notif?.appName || "Unknown")}
                    cssClasses={["stack-app-name"]}
                    halign={Gtk.Align.START}
                  />
                  <label
                    label={topNotification.as((notif) => notif?.summary || "")}
                    cssClasses={["stack-summary"]}
                    halign={Gtk.Align.START}
                    ellipsize={Pango.EllipsizeMode.END}
                  />
                </box>
                
                {/* Count Badge */}
                <box cssClasses={["notification-count-badge"]}>
                  <label
                    label={totalCount.as((count) => count.toString())}
                    cssClasses={["count-text"]}
                  />
                </box>
              </box>
              
              {/* Expand Indicator */}
              <box cssClasses={["expand-indicator"]}>
                <label
                tooltipText={'Tab to expand'}
                  cssClasses={["expand-hint"]}
                />
                <image
                  iconName="pan-down-symbolic"
                  pixelSize={20}
                  cssClasses={["expand-arrow"]}
                />
              </box>
            </box>
            
            {/* Fallback when no notifications */}
            <label 
              label="No notifications" 
              visible={topNotification.as((notif) => notif === null)}
            />
          </box>
        </box>

        {/* EXPANDED VIEW */}
        <box
          cssClasses={["notification-expanded"]}
          visible={isExpanded}
          orientation={Gtk.Orientation.VERTICAL}
        >
          {/* Collapse Button */}
          <button
            cssClasses={["collapse-button"]}
            onClicked={() => setIsExpanded(false)}
          >
            <box spacing={8}
            halign={Gtk.Align.CENTER}
            valign={Gtk.Align.CENTER}
            >
              
              <image iconName="pan-up-symbolic" pixelSize={16} />
              <label label="Collapse" cssClasses={["collapse-text"]} />
            </box>
          </button>

          {/* Scrollable Notification List */}
          <scrolledwindow
            cssClasses={["notification-scrolled"]}
            vexpand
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
      </box>
    </box>
  );
}