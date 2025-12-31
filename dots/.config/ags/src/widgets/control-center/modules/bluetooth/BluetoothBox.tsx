import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createBinding, createState, onCleanup } from "ags";
import Bluetooth from "gi://AstalBluetooth";
import { Icon } from "../../../../global/components/Icon";
import { BluetoothDevices } from "./BluetoothDevices";
import { bluetoothTooltip } from "../../../../utils/bluetooth";
import { startDeviceMonitoring } from "../../../../utils/bluetooth/device-list";

const ICON_PATH = "src/global/assets/svg/bluetooth";
const bluetooth_svg = `${ICON_PATH}/bluetooth.svg`;
const arrow_svg = `${ICON_PATH}/arrow.svg`;

export function BluetoothBox() {
  const bluetooth = Bluetooth.get_default();
  const [isExpanded, setIsExpanded] = createState(false);

  return (
    <box
      orientation={Gtk.Orientation.VERTICAL}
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
        <button
          cssClasses={createBinding(bluetooth, "isPowered").as(
            (powered) => powered ? ["toggle-button", "active"] : ["toggle-button"]
          )}
          onClicked={() => bluetooth.toggle()}
        >
          <Icon icon={bluetooth_svg} size={20} cssClasses={["toggle-icon"]} />
        </button>
        
        <button
          cssClasses={["toggle-info"]}
          hexpand
          onClicked={() => {
            if (bluetooth.isPowered) {
              setIsExpanded((prev) => !prev);
            }
          }}
        >
          <box>
            <label
              cssClasses={["toggle-label"]}
              hexpand
              halign={Gtk.Align.START}
              label={bluetoothTooltip}
            />
            <Icon 
              icon={arrow_svg} 
              size={16} 
              cssClasses={isExpanded.as(exp => 
                exp ? ["arrow-icon", "expanded"] : ["arrow-icon"]
              )}
            />
          </box>
        </button>
      </box>

      {/* Devices List Revealer */}
      <revealer
        transitionType={Gtk.RevealerTransitionType.SLIDE_DOWN}
        transitionDuration={250}
        revealChild={isExpanded}
        $={() => {
          const windowListener = app.connect("window-toggled", (_, window) => {
            if (
              window.name === "system-menu" &&
              !window.visible &&
              isExpanded.peek()
            ) {
              setIsExpanded(false);
            }
          });

          onCleanup(() => {
            app.disconnect(windowListener);
          });
        }}
      >
        <BluetoothDevices />
      </revealer>
    </box>
  );
}