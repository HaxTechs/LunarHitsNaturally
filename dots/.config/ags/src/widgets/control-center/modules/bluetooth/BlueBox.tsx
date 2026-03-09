import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding, createComputed, onCleanup } from "ags";
import Bluetooth from "gi://AstalBluetooth";
import { bluetoothTooltip } from "../../../../utils/bluetooth";
import { startDeviceMonitoring } from "../../../../utils/bluetooth/device-list";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../../services/ui/actionHint";

const LABEL_WIDTH_PX = 15;
const MAX_LABEL_CHARS = 7;

function truncateLabel(text: string) {
  if (text.length <= MAX_LABEL_CHARS) return text;
  return text.slice(0, MAX_LABEL_CHARS).trimEnd();
}

export function BluetoothBox() {
  const HINT = "Bluetooth";
  const bluetooth = Bluetooth.get_default();
  const displayLabel = createComputed(() => truncateLabel(bluetoothTooltip()));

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
      <Gtk.EventControllerMotion
        onEnter={() => setActionHoverHint(HINT)}
        onLeave={() => clearActionHoverHint(HINT)}
      />
      <box cssClasses={["bluetooth-header"]}>
        <button
          cssClasses={createBinding(bluetooth, "isPowered").as(
            (powered) => (powered ? ["toggle-button", "active"] : ["toggle-button"]),
          )}
          onClicked={() => bluetooth.toggle()}
        >
          <image
            iconName={"bluetooth-symbolic"}
            pixelSize={22}
            cssClasses={["toggle-icon"]}
          />
        </button>

        <button
          cssClasses={["toggle-info"]}
          tooltipText={bluetoothTooltip}
          onClicked={() => {
            if (bluetooth.isPowered) {
              const popup = app.get_window("bluetooth-popup");
              if (popup) {
                popup.set_visible(true);
              }
            }
          }}
        >
          <box cssClasses={["toggle-info-content"]} spacing={8}>
            <overlay
              cssClasses={["toggle-text-overlay"]}
              widthRequest={LABEL_WIDTH_PX}
              hexpand={false}
            >
              <label
                cssClasses={["toggle-label", "toggle-fade-label"]}
                xalign={0}
                singleLineMode
                label={displayLabel}
              />
              <box
                $type="overlay"
                cssClasses={["toggle-fade-mask"]}
                canTarget={false}
                halign={Gtk.Align.END}
              />
            </overlay>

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
