
// =============================================================================
// FILE 2: src/widgets/bar/modules/Clock.tsx
// =============================================================================

import { Gtk } from "ags/gtk4";
import Variable from "resource:///com/github/Aylur/ags/variable.js";
import GLib from "gi://GLib?version=2.0";

export function Clock() {
  // Update time every second
  const time = Variable("").poll(1000, () => {
    const now = GLib.DateTime.new_now_local();
    return now.format("%H:%M:%S") || "";
  });

  const date = Variable("").poll(1000, () => {
    const now = GLib.DateTime.new_now_local();
    return now.format("%A, %B %d") || "";
  });

  return (
    <button
      className="clock"
      tooltipText={date()}
      onClicked={() => {
        console.log("[Lunar] Clock clicked - TODO: Open calendar");
      }}
    >
      <box spacing={8}>
        <icon icon="calendar-symbolic" pixelSize={16} />
        <label label={time()} className="clock-time" />
      </box>
    </button>
  );
}
