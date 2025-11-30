
// =============================================================================
// FILE 3: src/widgets/bar/modules/
// =============================================================================

import { Gtk } from "ags/gtk4";
import tray from "gi://AstalTray";

export function SystemTray() {
  const trayInstance = tray.get_default();

  return (
    <box className="system-tray" spacing={4}>
      {bind(trayInstance, "items").as((items) => {
        return items.map((item) => {
          // Get menu if it exists
          const menu = item.create_menu();

          return (
            <button
              key={item.item_id}
              className="tray-item"
              tooltipMarkup={bind(item, "tooltipMarkup")}
              onClicked={(self, event) => {
                if (event.button === 1) {
                  // Left click - activate
                  item.activate(0, 0);
                } else if (event.button === 3 && menu) {
                  // Right click - show menu
                  menu.popup_at_widget(
                    self,
                    Gtk.PositionType.BOTTOM,
                    Gtk.Align.END,
                    null
                  );
                }
              }}
            >
              <icon gIcon={bind(item, "gicon")} pixelSize={16} />
            </button>
          );
        });
      })}
    </box>
  );
}
