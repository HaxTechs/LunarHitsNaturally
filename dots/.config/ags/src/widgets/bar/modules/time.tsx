import { Gtk } from "ags/gtk4";
import GLib from "gi://GLib";
import { createPoll } from "ags/time";

interface TimeProps {
  format?: string;
  showCalendar?: boolean;
}

/**
 * Time Module - Clock with calendar popup
 * Updates every second, shows calendar on click
 */
export function Time({ 
  format = "%H:%M", 
  showCalendar = true 
}: TimeProps = {}) {
  
  // Poll every second for time updates
  const time = createPoll("", 1000, () => {
    return GLib.DateTime.new_now_local().format(format)!;
  });

  // Full date for calendar header (updates every minute)
  const date = createPoll("", 60000, () => {
    return GLib.DateTime.new_now_local().format("%A, %B %d, %Y")!;
  });

  if (!showCalendar) {
    // Simple label without popup
    return (
      <box cssClasses={["bar-time"]}>
        <label label={time} cssClasses={["time-label"]} />
      </box>
    );
  }

  // With calendar popup
  return (
    <menubutton cssClasses={["bar-time", "bar-time-menu"]}>
      <box spacing={8}>
        <label label="󰥔" cssClasses={["time-icon"]} />
        <label label={time} cssClasses={["time-label"]} />
      </box>
      <popover cssClasses={["calendar-popover"]}>
        <box 
          cssClasses={["calendar-container"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={12}
        >
          {/* Full date header */}
          <label 
            label={date}
            cssClasses={["calendar-date"]}
          />
          
          {/* GTK Calendar widget */}
          <Gtk.Calendar cssClasses={["calendar-widget"]} />
        </box>
      </popover>
    </menubutton>
  );
}