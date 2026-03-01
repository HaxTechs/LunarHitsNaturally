import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding, onCleanup } from "ags";
import Bluetooth from "gi://AstalBluetooth";
import { bluetoothTooltip } from "../../../../utils/bluetooth";
import { startDeviceMonitoring } from "../../../../utils/bluetooth/device-list";
import { createMarqueeText } from "../common/marquee";

export function BluetoothBox() {
  const bluetooth = Bluetooth.get_default();
  const MARQUEE_WIDTH = 7;
  const marqueeLabel = createMarqueeText(bluetoothTooltip, {
    width: MARQUEE_WIDTH,
    speedMs: 380,
  });

  return (
    <box
      cssClasses={["bluetooth-box", "expandable-section"]}
      $={() => {
        const cleanup = startDeviceMonitoring();
        
        onCleanup(() => {
          if (cleanup) cleanup();
        });
      }}
    >
      {/* Bluetooth Toggle Header */}
      <box cssClasses={["bluetooth-header"]}>
        {/* Icon button */}
        <button
          cssClasses={createBinding(bluetooth, "isPowered").as(
            (powered) => powered ? ["toggle-button", "active"] : ["toggle-button"]
          )}
          onClicked={() => bluetooth.toggle()}
        >
          <image
            iconName={"bluetooth-symbolic"}
            pixelSize={22}
            cssClasses={["toggle-icon"]}
          />
        </button>
        
        {/* Label button */}
        <button
          cssClasses={["toggle-info"]}
          tooltipText={bluetoothTooltip}
          onClicked={() => {
            if (bluetooth.isPowered) {
              // Open Bluetooth popup
              const popup = app.get_window("bluetooth-popup");
              if (popup) {
                popup.set_visible(true);
              }
            }
          }}
        >
          <box cssClasses={["toggle-info-content"]} spacing={8}>
            <label
              cssClasses={["toggle-label"]}
              xalign={0}
              widthChars={MARQUEE_WIDTH}
              maxWidthChars={MARQUEE_WIDTH}
              singleLineMode
              label={marqueeLabel}
            />
            <image 
              iconName={"arrow-symbolic"} 
              pixelSize={16} 
              cssClasses={["arrow-icon"]}
            />
          </box>
        </button>
      </box>
    </box>
  );
}
