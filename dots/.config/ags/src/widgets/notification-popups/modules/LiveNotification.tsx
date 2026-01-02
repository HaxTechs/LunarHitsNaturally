import { onCleanup, onMount } from "ags";
import Notifd from "gi://AstalNotifd";
import GLib from "gi://GLib";
import { BaseNotification } from "../../notifications/modules/Notification";

// Convert live notification to display format
function liveToDisplay(n: Notifd.Notification) {
  return {
    id: n.id,
    appName: n.appName || "Unknown",
    summary: n.summary,
    body: n.body || undefined,
    appIcon: n.appIcon || undefined,
    image: n.image || undefined,
    desktopEntry: n.desktopEntry || undefined,
    time: n.time,
    actions: n.actions.map((a) => ({
      label: a.label,
      action: a.id,
    })),
    urgency: n.urgency,
  };
}

// Create timeout manager for auto-dismiss
function createTimeoutManager(
  dismissCallback: () => void,
  timeoutDelay: number
) {
  let isHovered = false;
  let timeoutId: number | null = null;

  const clearTimeout = () => {
    if (timeoutId !== null) {
      GLib.source_remove(timeoutId);
      timeoutId = null;
    }
  };

  const setupTimeout = () => {
    clearTimeout();

    if (!isHovered) {
      timeoutId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, timeoutDelay, () => {
        clearTimeout();
        dismissCallback();
        return GLib.SOURCE_REMOVE;
      });
    }
  };

  return {
    setupTimeout,
    clearTimeout,
    handleHover: () => {
      isHovered = true;
      clearTimeout();
    },
    handleHoverLost: () => {
      isHovered = false;
      setupTimeout();
    },
    cleanup: clearTimeout,
  };
}

export function LiveNotification({
  notification,
}: {
  notification: Notifd.Notification;
}) {
  const notifd = Notifd.get_default();
  const TIMEOUT_DELAY = 5000; // 5 seconds

  const timeoutManager = createTimeoutManager(
    () => notification.dismiss(),
    TIMEOUT_DELAY
  );

  onMount(() => {
    timeoutManager.setupTimeout();
  });

  onCleanup(() => {
    timeoutManager.cleanup();
  });

  const handleClick = (button: number) => {
    try {
      switch (button) {
        case 1: // PRIMARY/LEFT - Invoke first action or dismiss
          if (notification.actions && notification.actions.length > 0) {
            const actionId = notification.actions[0].id;
            notification.invoke(actionId);
          }
          break;
        case 2: // MIDDLE - Dismiss all
          notifd.get_notifications().forEach((n) => n.dismiss());
          break;
        case 3: // SECONDARY/RIGHT - Dismiss this one
          notification.dismiss();
          break;
      }
    } catch (error) {
      console.error("Error handling live notification click:", error);
    }
  };

  return (
    <BaseNotification
      notification={liveToDisplay(notification)}
      variant="live"
      onClick={handleClick}
      onHover={() => timeoutManager.handleHover()}
      onHoverLost={() => timeoutManager.handleHoverLost()}
      cssClasses={["live-notification"]}
      maxWidth={380}
    />
  );
}