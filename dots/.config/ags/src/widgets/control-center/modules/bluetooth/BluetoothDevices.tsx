import { Gtk } from "ags/gtk4";
import { createBinding, createComputed, For } from "ags";
import Bluetooth from "gi://AstalBluetooth";
import { Icon } from "../../../../global/components/Icon";
import { BluetoothItem } from "./BluetoothItem";
import { scanDevices, stopScan } from "../../../../utils/bluetooth";

const ICON_PATH = "src/global/assets/svg/bluetooth";
const refresh_svg = `${ICON_PATH}/refresh.svg`;
const stop_svg = `${ICON_PATH}/stop.svg`;

export function BluetoothDevices() {
  const bluetooth = Bluetooth.get_default();
  const devices = createBinding(bluetooth, "devices");
  
  const connectedDevices = createComputed(() =>
    devices.peek().filter((device) => device.name != null && device.connected)
  );
  
  const pairedDevices = createComputed(() =>
    devices.peek().filter((device) => device.name != null && device.paired && !device.connected)
  );
  
  const unpairedDevices = createComputed(() =>
    devices.peek().filter((device) => device.name != null && !device.paired)
  );
  
  const hasDevices = createComputed(() =>
    devices.peek().filter((device) => device.name != null).length > 0
  );
  
  const hasKnownDevices = createComputed(() =>
    connectedDevices.peek().length > 0 || pairedDevices.peek().length > 0
  );

  return (
    <box
      orientation={Gtk.Orientation.VERTICAL}
      cssClasses={["bluetooth-content"]}
    >
      {/* Empty State */}
      <box visible={hasDevices.as((has) => !has)}>
        <label
          label="No devices found"
          cssClasses={["empty-label"]}
          halign={Gtk.Align.CENTER}
          hexpand
        />
      </box>

      {/* My Devices Section */}
      <box orientation={Gtk.Orientation.VERTICAL} visible={hasKnownDevices}>
        <label 
          label="My Devices" 
          cssClasses={["section-label"]}
          halign={Gtk.Align.START}
        />

        {/* Connected Devices */}
        <box
          orientation={Gtk.Orientation.VERTICAL}
          visible={connectedDevices.as((devices) => devices.length > 0)}
        >
          <For each={connectedDevices}>
            {(device) => <BluetoothItem device={device} />}
          </For>
        </box>

        {/* Paired Devices */}
        <box
          orientation={Gtk.Orientation.VERTICAL}
          visible={pairedDevices.as((devices) => devices.length > 0)}
        >
          <For each={pairedDevices}>
            {(device) => <BluetoothItem device={device} />}
          </For>
        </box>
      </box>

      {/* Available Devices */}
      <box
        orientation={Gtk.Orientation.VERTICAL}
        visible={unpairedDevices.as((devices) => devices.length > 0)}
      >
        <label 
          label="Available Devices" 
          cssClasses={["section-label"]}
          halign={Gtk.Align.START}
        />
        <For each={unpairedDevices}>
          {(device) => <BluetoothItem device={device} />}
        </For>
      </box>

      {/* Control Buttons */}
      <box cssClasses={["bluetooth-actions"]} spacing={8}>
        <button
          cssClasses={createBinding(bluetooth.adapter, "discovering").as(
            (discovering) => discovering ? ["icon-button", "scanning"] : ["icon-button"]
          )}
          onClicked={() => {
            bluetooth.adapter?.discovering ? stopScan() : scanDevices();
          }}
          tooltipText={createBinding(bluetooth.adapter, "discovering").as(
            (discovering) => discovering ? "Stop Scan" : "Scan"
          )}
        >
          <box spacing={8}>
            <image
              iconName={createBinding(bluetooth.adapter, "discovering").as(
                (discovering) => discovering ? "process-stop-symbolic" : "view-refresh-symbolic"
              )}
            />
            {/* Show text when scanning */}
            <label
              label="Scanning..."
              cssClasses={["scanning-label"]}
              visible={createBinding(bluetooth.adapter, "discovering")}
            />
          </box>
        </button>

        <box hexpand />
      </box>
    </box>
  );
}