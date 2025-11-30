// src/widgets/notifications/index.tsx - Fixed for GTK4
// LunarHitsNaturally - Notification Popup Window

import { notificationManager } from "../../services/notifications/manager";
import { Notification } from "./modules/Notification";

// Import AGS globals
const { app, Astal } = globalThis as any;

export function NotificationPopups(monitor: number = 0) {
  // For now, just log that notifications are initialized
  // Window creation will be implemented later
  console.log(`✅ Notifications initialized on monitor ${monitor}`);
}