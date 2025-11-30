**Key Notes**

- **Imports**
import app from "ags/gtk4/app"
import { Astal, Gtk, Gdk } from "ags/gtk4"
import { execAsync } from "ags/process"
import { createPoll } from "ags/time"



```typescript
import app from "ags/gtk4/app"
import { Astal, Gtk, Gdk } from "ags/gtk4"
import { execAsync } from "ags/process"
import { createPoll } from "ags/time"

export default function Bar(gdkmonitor: Gdk.Monitor) {
  const time = createPoll("", 1000, "date")
  const { TOP, LEFT, RIGHT } = Astal.WindowAnchor

  return (
    <window
      visible
      name="bar"
      class="Bar"
      gdkmonitor={gdkmonitor}
      exclusivity={Astal.Exclusivity.EXCLUSIVE}
      anchor={TOP | LEFT | RIGHT}
      application={app}
    >
      <centerbox cssName="centerbox">
        <button
          $type="start"
          onClicked={() => execAsync("echo hello").then(console.log)}
          hexpand
          halign={Gtk.Align.CENTER}
        >
          <label label="Welcome to AGS!" />
        </button>
        <box $type="center" />
        <menubutton $type="end" hexpand halign={Gtk.Align.CENTER}>
          <label label={time} />
          <popover>
            <Gtk.Calendar />
          </popover>
        </menubutton>
      </centerbox>
    </window>
  )
}
```

Hm man, i'm so exhausted, hm. I did alot heavely changed the code, now i see this when i run. 
I'm not sure what i did wrong. here's what i see: 
ags run app.ts

(gjs:137581): Adwaita-WARNING **: 06:27:02.826: Using GtkSettings:gtk-application-prefer-dark-theme with libadwaita is unsupported. Please use AdwStyleManager:color-scheme instead.
Gjs-Console-Message: 06:27:02.959: [Lunar] Notification manager initialized
lunar-Message: 06:27:02.961: 🌙 Lunar starting...
lunar-Message: 06:27:02.961: 📺 Found 2 monitor(s)
lunar-Message: 06:27:02.961: ✅ Notifications initialized on monitor 0
lunar-Message: 06:27:02.961: ✅ Notifications initialized on monitor 1
lunar-Message: 06:27:02.962: ✅ Lunar started successfully!
instance "lunar" has no request handler implemented

then i run:
notify-send "Test" "Hello Lunar!"
and i see this:
GDBus.Error:org.freedesktop.DBus.Error.NoReply: Remote peer disconnected

i took a deep look at matshell's backend and this is what i learned:
Backend Integration (utils/notifd/)
index.ts: Exports all notification utilities

NotificationManager - Singleton for managing stored notifications
createTimeoutManager - Auto-dismiss functionality
createNotificationTimeLabel, urgency - Formatting utilities
liveToStored, liveToDisplay - Data adapters
types.ts: Type definitions

DisplayNotification - For UI rendering (live + stored)
StoredNotification - Persistent notifications with seen flag
TimeoutManager - Interface for auto-dismiss logic
manager.ts: NotificationManager class

Manages persistent notification storage in ~/.cache/ags/notifications.json
Reactive accessors: activeNotifications, unreadCount, hasNotifications
Methods: dismissNotification(), markAsSeen(), clearAllNotifications()
Listens to AstalNotifd "notified" signals to store incoming notifications
timeout.ts: Auto-dismiss functionality

createTimeoutManager() returns object with hover pause/resume
Uses GLib timeouts with 3-second default delay
Pauses on hover, resumes when hover lost
formatting.ts: Display formatting

createNotificationTimeLabel() - Relative time for stored, absolute for live
urgency() - Maps Notifd.Urgency to CSS classes ("low", "normal", "critical")
adapters.ts: Data transformation

liveToDisplay() - Converts AstalNotifd.Notification to DisplayNotification
liveToStored() - Converts to StoredNotification with timestamp scaling

Widget Implementation
Live Notifications (widgets/notifications/)
main.tsx: Top-level notification window

Anchored TOP|RIGHT, only shows when not in DND and has notifications
Uses reactive binding to AstalNotifd notifications array
modules/LiveNotification.tsx: Individual live notification

Wraps BaseNotification with timeout manager
Click handling: Left=invoke action, Middle=dismiss all, Right=dismiss single
Auto-dismisses after 3 seconds unless hovered
modules/Notification.tsx: BaseNotification component

Renders header (app name, time, dismiss button), content (icon, title, body), actions
Supports "live" vs "stored" variants with different behaviors
Handles hover states and click events
modules/Icon.tsx: Notification icon rendering

Handles app icons, image attachments, fallback to generic icons
Notification Center (widgets/system-menu/modules/notification-center/)
main.tsx: NotificationBox in system menu

Toggle button for DND mode with dynamic icons
Expandable list with unread count badge
Marks notifications as seen when expanded
modules/NotificationList.tsx: Stored notification list

Sections: "New Notifications" and "Earlier Notifications"
Uses BaseNotification with dismiss/mark-as-read actions
Control buttons: Clear all, Mark all read
Shows "X more notifications..." when limited by max-notifications option
Key Features
Dual Display Modes:

Live: Popup notifications with auto-dismiss
Stored: Persistent in notification center with seen/unseen states
DND Support:

Hides live notifications when enabled
Visual indicator in notification center toggle
Persistence:

Notifications survive restarts via JSON cache
Configurable max visible count (default 4)
Rich Interactions:

Action buttons on notifications
Hover to pause auto-dismiss
Click to dismiss or invoke actions
Reactive Architecture:

All components use AGS reactive bindings
Automatic UI updates when notification state changes
Integration Points
AstalNotifd: Core notification daemon integration
Options: notification-center.max-notifications for limiting display
System Menu: Embedded notification center toggle and list
Bar: Could integrate notification indicators (not currently implemented)

the main thing here is the backend system since that's crucial for the frontend to work. we don't have a bar and a noti center yet, but we do have the backend system.. So i am proposing copying over the backend system from matshell and then we can build the frontend on top of it.. what do you think? 