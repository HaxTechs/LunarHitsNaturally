import { Gtk } from "ags/gtk4";
import { For } from "ags";
import { BluetoothItem } from "./BluetoothItem";
import { scanDevices, stopScan } from "../../../../utils/bluetooth";
import {
  connectedDevices,
  pairedDevices,
  availableDevices,
  isScanning,
} from "../../../../utils/bluetooth/state";

export function BluetoothDevices() {
  return (
    <box
      orientation={Gtk.Orientation.VERTICAL}
      cssClasses={["bluetooth-content"]}
    >
      {/* Empty State */}
      <box visible={connectedDevices.as(c => 
        c.length === 0 && pairedDevices.peek().length === 0 && availableDevices.peek().length === 0
      )}>
        <label
          label="No devices found"
          cssClasses={["empty-label"]}
          halign={Gtk.Align.CENTER}
          hexpand
        />
      </box>

      {/* My Devices Section */}
      <box 
        orientation={Gtk.Orientation.VERTICAL}
        visible={connectedDevices.as(c => 
          c.length > 0 || pairedDevices.peek().length > 0
        )}
      >
        <label 
          label="My Devices" 
          cssClasses={["section-label"]}
          halign={Gtk.Align.START}
        />

        {/* Connected Devices */}
        <box
          orientation={Gtk.Orientation.VERTICAL}
          visible={connectedDevices.as(devices => devices.length > 0)}
        >
          <For each={connectedDevices}>
            {(device) => <BluetoothItem device={device} />}
          </For>
        </box>

        {/* Paired Devices */}
        <box
          orientation={Gtk.Orientation.VERTICAL}
          visible={pairedDevices.as(devices => devices.length > 0)}
        >
          <For each={pairedDevices}>
            {(device) => <BluetoothItem device={device} />}
          </For>
        </box>
      </box>

      {/* Available Devices */}
      <box
        orientation={Gtk.Orientation.VERTICAL}
        visible={availableDevices.as(devices => devices.length > 0)}
      >
        <label 
          label="Available Devices" 
          cssClasses={["section-label"]}
          halign={Gtk.Align.START}
        />
        <For each={availableDevices}>
          {(device) => <BluetoothItem device={device} />}
        </For>
      </box>

      {/* Control Buttons */}
      <box cssClasses={["bluetooth-actions"]} spacing={8}>
        <button
          cssClasses={isScanning.as(
            (scanning) => scanning ? ["icon-button", "scanning"] : ["icon-button"]
          )}
          onClicked={() => {
            const scanning = isScanning.peek();
            if (scanning) {
              stopScan();
            } else {
              scanDevices();
            }
          }}
          tooltipText={isScanning.as(
            (scanning) => scanning ? "Stop Scan" : "Scan"
          )}
        >
          <box 
          spacing={8}
          halign={Gtk.Align.CENTER}
          valign={Gtk.Align.CENTER}
          >
            <image
              iconName={isScanning.as(
                (scanning) => scanning ? "process-stop-symbolic" : "view-refresh-symbolic"
              )}
            />
            <label
              label="Scanning..."
              cssClasses={["scanning-label"]}
              visible={isScanning}
            />
          </box>
        </button>

        <box hexpand />
      </box>
    </box>
  );
}