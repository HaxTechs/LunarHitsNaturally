import Notifd from "gi://AstalNotifd";
import type { DisplayNotification, StoredNotification } from "./types";


//some little branding adjustments
function formatAppName(appName: string | null): string {
  if (!appName) return "System";
  
  const name = appName.toLowerCase().trim();
  
  const nameReplacements: Record<string, string> = {
    "notify-send": "Lunar",
    "notification": "System",
    "system": "System",
    "libnotify": "System",   
  };
  
  if (nameReplacements[name]) {
    return nameReplacements[name];
  }
  
  return appName.charAt(0).toUpperCase() + appName.slice(1);
}

export function liveToDisplay(
  notification: Notifd.Notification,
): DisplayNotification {
  const convertedActions = (notification.actions || []).map((action: any) => ({
    label: action.label || action.name || action.text || String(action),
    action: action.id || action.key || action.action || String(action),
  }));

  return {
    id: notification.id,
    appName: formatAppName(notification.appName),
    summary: notification.summary || "",
    body: notification.body,
    appIcon: notification.appIcon,
    image: notification.image,
    desktopEntry: notification.desktopEntry,
    time: notification.time,
    urgency: notification.urgency || Notifd.Urgency.NORMAL,
    actions: convertedActions,
  };
}

export function liveToStored(
  notification: Notifd.Notification,
): StoredNotification {
  const convertedActions = (notification.actions || []).map((action: any) => ({
    label: action.label || action.name || action.text || String(action),
    action: action.id || action.key || action.action || String(action),
  }));

  return {
    id: notification.id,
    appName: formatAppName(notification.appName),
    summary: notification.summary || "",
    body: notification.body,
    appIcon: notification.appIcon,
    image: notification.image,
    desktopEntry: notification.desktopEntry,
    time: notification.time * 1000,
    urgency: notification.urgency || Notifd.Urgency.NORMAL,
    actions: convertedActions,
    seen: false,
  };
}