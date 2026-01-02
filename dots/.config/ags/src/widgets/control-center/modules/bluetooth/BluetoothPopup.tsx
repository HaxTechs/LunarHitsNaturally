import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createBinding, createComputed, For, onCleanup } from "ags";
import Bluetooth from "gi://AstalBluetooth";
import app from "ags/gtk4/app";
import { BluetoothItem } from "./BluetoothItem";
import { scanDevices, stopScan } from "../../../../utils/bluetooth";

export function BluetoothPopup() {
  const bluetooth = Bluetooth.get_default();
  const devices = createBinding(bluetooth, "devices");
  
  const isDiscovering = createBinding(bluetooth.adapter, "discovering");
  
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
    <window
      name="bluetooth-popup"
      namespace="bluetooth-popup"
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.NORMAL}
      keymode={Astal.Keymode.ON_DEMAND}
      visible={false}
      anchor={
        Astal.WindowAnchor.TOP |
        Astal.WindowAnchor.RIGHT
      }
      application={app}
      $={(self: Astal.Window) => {
        // Click outside to close
        const controller = new Gtk.GestureClick();
        controller.connect("pressed", () => {
          self.set_visible(false);
        });

        // Keyboard handler
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_ctrl, keyval) => {
          if (keyval === Gdk.KEY_Escape) {
            self.set_visible(false);
            return true;
          }
          return false;
        });

        self.add_controller(controller);
        self.add_controller(keyController);

        onCleanup(() => {
          // Stop scanning when popup closes
          if (bluetooth.adapter?.discovering) {
            stopScan();
          }
        });
      }}
    >
      <box
        cssClasses={["bluetooth-popup-backdrop"]}
        hexpand
        vexpand
      >
        <box hexpand />
        <box
          cssClasses={["bluetooth-popup-container"]}
          valign={Gtk.Align.START}
          halign={Gtk.Align.END}
        >
          <box
            orientation={Gtk.Orientation.VERTICAL}
            cssClasses={["bluetooth-popup"]}
            $={(self: Gtk.Box) => {
              // Stop propagation so clicking inside doesn't close
              const controller = new Gtk.GestureClick();
              controller.connect("pressed", () => {
                return true; // Stop propagation
              });
              self.add_controller(controller);
            }}
          >
            {/* Header */}
            <box cssClasses={["bluetooth-popup-header"]}>
              <label
                label="Bluetooth Devices"
                cssClasses={["popup-title"]}
                halign={Gtk.Align.START}
                hexpand
              />
              <button
                cssClasses={["close-button"]}
                onClicked={() => {
                  const win = app.get_window("bluetooth-popup");
                  if (win) win.set_visible(false);
                }}
              >
                <image iconName="window-close-symbolic" pixelSize={16} />
              </button>
            </box>

            {/* Content */}
            <box
              orientation={Gtk.Orientation.VERTICAL}
              cssClasses={["bluetooth-popup-content"]}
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
                  cssClasses={isDiscovering.as(
                    (discovering) => discovering ? ["icon-button", "scanning"] : ["icon-button"]
                  )}
                  onClicked={() => {
                    const discovering = isDiscovering.peek();
                    if (discovering) {
                      stopScan();
                    } else {
                      scanDevices();
                    }
                  }}
                  tooltipText={isDiscovering.as(
                    (discovering) => discovering ? "Stop Scan" : "Scan"
                  )}
                >
                  <box spacing={8}>
                    <image
                      iconName={isDiscovering.as(
                        (discovering) => discovering ? "process-stop-symbolic" : "view-refresh-symbolic"
                      )}
                    />
                    <label
                      label="Scanning..."
                      cssClasses={["scanning-label"]}
                      visible={isDiscovering}
                    />
                  </box>
                </button>

                <box hexpand />
              </box>
            </box>
          </box>
        </box>
      </box>
    </window>
  );
}