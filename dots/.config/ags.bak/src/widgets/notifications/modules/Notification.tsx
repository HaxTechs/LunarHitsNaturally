// src/widgets/notifications/modules/Notification.tsx
// LunarHitsNaturally - Base Notification Component

import { Gtk } from "ags/gtk4";
import notifd from "gi://AstalNotifd";
import { urgency } from "../../../services/notifications/formatting";

interface NotificationProps {
  notification: notifd.Notification;
  variant: "live" | "stored";
  onDismiss?: () => void;
}

export function Notification({ notification, variant, onDismiss }: NotificationProps) {
  const urgencyClass = urgency(notification.urgency);

  const handleActionClick = (actionId: string) => {
    console.log(`[Lunar] Invoking action: ${actionId}`);
    notification.invoke(actionId);
  };

  const handleDismissClick = () => {
    console.log(`[Lunar] Dismissing notification ${notification.id}`);
    if (onDismiss) {
      onDismiss();
    } else {
      notification.dismiss();
    }
  };

  return (
    <box
      className={`notification notification-${urgencyClass} notification-${variant}`}
      vertical={true}
    >
      {/* Header */}
      <box className="notification-header" spacing={8}>
        <box className="notification-header-left" hexpand={true} spacing={8}>
          <icon
            icon={notification.app_icon || "dialog-information-symbolic"}
            className="notification-app-icon"
            pixelSize={20}
          />
          <label
            label={notification.app_name || "System"}
            className="notification-app-name"
            xalign={0}
          />
        </box>
        <button
          className="notification-close"
          onClicked={handleDismissClick}
          tooltipText="Dismiss"
        >
          <icon icon="window-close-symbolic" pixelSize={16} />
        </button>
      </box>

      {/* Content */}
      <box className="notification-content" vertical={true} spacing={4}>
        {/* Image (if present) */}
        {notification.image && (
          <box className="notification-image">
            <icon icon={notification.image} pixelSize={64} />
          </box>
        )}

        {/* Summary */}
        {notification.summary && (
          <label
            label={notification.summary}
            className="notification-summary"
            wrap={true}
            xalign={0}
            maxWidthChars={40}
          />
        )}

        {/* Body */}
        {notification.body && (
          <label
            label={notification.body}
            className="notification-body"
            wrap={true}
            xalign={0}
            maxWidthChars={40}
            lines={3}
            ellipsize={Gtk.EllipsizeMode.END}
          />
        )}

        {/* Actions */}
        {notification.actions.length > 0 && (
          <box className="notification-actions" spacing={8}>
            {notification.actions.map((action: any) => (
              <button
                key={action.id}
                className="notification-action"
                onClicked={() => handleActionClick(action.id)}
              >
                <label label={action.label} />
              </button>
            ))}
          </box>
        )}
      </box>
    </box>
  );
}