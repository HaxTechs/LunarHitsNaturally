import app from "ags/gtk4/app";
import { Gtk } from "ags/gtk4";
import { createState, onCleanup } from "ags";
import Pango from "gi://Pango";
import { Icon } from "../../../../global/components/Icon";
import { createDeviceManager, isExpanded } from "../../../../utils/bluetooth";

const ICON_PATH = "src/global/assets/svg/bluetooth";

export function BluetoothItem({ device }: { device: any }) {
  const [itemButtonsRevealed, setItemButtonsRevealed] = createState(false);
  const deviceManager = createDeviceManager(device);

  return (
    <box orientation={Gtk.Orientation.VERTICAL} cssClasses={["bt-device-item"]}>
      {/* Device Name Button */}
      <button
        hexpand
        cssClasses={deviceManager.connectionClasses}
        onClicked={() => setItemButtonsRevealed((prev) => !prev)}
      >
        <box>
          <label
            halign={Gtk.Align.START}
            maxWidthChars={24}
            ellipsize={Pango.EllipsizeMode.END}
            label={deviceManager.displayInfo.as(
              (info) => `${info.name}${info.batteryText}`
            )}
          />
        </box>
      </button>

      {/* Action Buttons Revealer */}
      <revealer
        revealChild={itemButtonsRevealed}
        transitionDuration={200}
        transitionType={Gtk.RevealerTransitionType.SLIDE_DOWN}
        $={() => {
          const unsubscribeParent = isExpanded.subscribe(() => {
            if (!isExpanded.peek()) setItemButtonsRevealed(false);
          });

          const windowListener = app.connect("window-toggled", (_, window) => {
            if (
              window.name === "system-menu" &&
              !window.visible &&
              itemButtonsRevealed.peek()
            ) {
              setItemButtonsRevealed(false);
            }
          });

          onCleanup(() => {
            app.disconnect(windowListener);
            unsubscribeParent();
          });
        }}
      >
        <box
          orientation={Gtk.Orientation.HORIZONTAL}
          cssClasses={["bt-button-container"]}
          homogeneous
        >
          {/* Connect/Disconnect Button */}
          <button
            hexpand
            cssClasses={deviceManager.isConnected.as((connected) =>
              connected ? ["icon-button", "active"] : ["icon-button"]
            )}
            visible={deviceManager.isPaired}
            onClicked={() => {
              deviceManager.isConnected.peek()
                ? deviceManager.disconnect()
                : deviceManager.connect();
            }}
            tooltipText={deviceManager.connectionTooltip}
          >
            {/* Use custom SVG icons */}
            <Icon 
              icon={deviceManager.isConnected.as(connected => 
                connected 
                  ? `${ICON_PATH}/bluetooth_disabled.svg`
                  : `${ICON_PATH}/bluetooth_connected.svg`
              )}
              size={20}
            />
          </button>

          {/* Trust Button */}
          <button
            hexpand
            cssClasses={deviceManager.isTrusted.as((trusted) =>
              trusted ? ["icon-button", "active"] : ["icon-button"]
            )}
            visible={deviceManager.isPaired}
            onClicked={() => deviceManager.toggleTrust()}
            tooltipText={deviceManager.trustTooltip}
          >
            {/* Trust icon using GTK symbolic */}
            <image 
              iconName={deviceManager.trustIcon.as(icon => icon)} 
            />
          </button>

          {/* Pair/Unpair Button */}
          <button
            hexpand
            cssClasses={deviceManager.isPaired.as((paired) =>
              paired ? ["icon-button", "active"] : ["icon-button"]
            )}
            onClicked={() => {
              deviceManager.isPaired.peek()
                ? deviceManager.unpair()
                : deviceManager.pair();
            }}
            tooltipText={deviceManager.pairTooltip}
          >
            {/* Custom pair/unpair icons */}
            <Icon 
              icon={deviceManager.isPaired.as(paired => 
                paired 
                  ? `${ICON_PATH}/unpair.svg`  // (to unpair)
                  : `${ICON_PATH}/pair.svg`  //  (to pair)
              )}
              size={20}
            />
          </button>
        </box>
      </revealer>
    </box>
  );
}