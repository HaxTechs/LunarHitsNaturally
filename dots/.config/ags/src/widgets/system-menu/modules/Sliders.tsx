import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Wp from "gi://AstalWp";
import Brightness from "../../../utils/brightness";
import { Icon } from "../../../global/components/Icon";

const ICON_PATH = "src/global/assets/svg/Qs";
const volume_svg = `${ICON_PATH}/volume.svg`;
const microphone_svg = `${ICON_PATH}/mic.svg`;
const brightness_svg = `${ICON_PATH}/brightness.svg`;

export function Sliders() {
  const speaker = Wp.get_default()!.audio.defaultSpeaker;
  const microphone = Wp.get_default()!.get_default_microphone();
  const brightness = Brightness.get_default();

  return (
    <box cssClasses={["sliders"]} orientation={Gtk.Orientation.VERTICAL}>
      {/* Volume Slider */}
      <box cssClasses={["volume", "slider-row"]}>
        <button cssClasses={["slider-icon-button"]}>
          <Icon icon={volume_svg} size={18} cssClasses={["slider-icon"]} />
        </button>
        <slider
          cssClasses={["slider"]}
          value={createBinding(speaker, "volume")}
          onChangeValue={(self) => {
            speaker.volume = self.value;
          }}
          valign={Gtk.Align.CENTER}
          hexpand
        />
      </box>

      {/* Microphone Slider */}
      <box
        cssClasses={["volume", "slider-row"]}
        // visible={createBinding(microphone, "stream").as((s) => s !== null)}
      >
        <button cssClasses={["slider-icon-button"]}>
          <Icon icon={microphone_svg} size={18} cssClasses={["slider-icon"]} />
        </button>
        <slider
          cssClasses={["slider"]}
          value={createBinding(microphone, "volume")}
          onChangeValue={(self) => {
            microphone.volume = self.value;
          }}
          valign={Gtk.Align.CENTER}
          hexpand
        />
      </box>

      {/* Brightness Slider */}
      <box cssClasses={["brightness", "slider-row"]} visible={brightness.hasBacklight}>
        <button cssClasses={["slider-icon-button"]}>
          <Icon icon={brightness_svg} size={18} cssClasses={["slider-icon"]} />
        </button>
        <slider
          cssClasses={["slider"]}
          value={createBinding(brightness, "screen")}
          min={0.01}
          max={1}
          valign={Gtk.Align.CENTER}
          hexpand
          $={(self) => {
            // Track dragging state to prevent ping-pong effect
            let isDragging = false;

            // Use GTK4 drag signals for more reliable drag state detection
            // These are more reliable than button-press/release in GTK4
            self.connect("drag-begin", () => {
              isDragging = true;
            });

            self.connect("drag-end", () => {
              isDragging = false;
              // Commit final value on drag end
              // Service debouncing handles the hardware write optimization
              brightness.screen = self.value;
            });

            // Update service directly during drag
            // Service already has 50ms debounce, so no need for additional throttling
            self.connect("value-changed", () => {
              if (isDragging) {
                // Direct call - Service debouncing handles rapid writes
                brightness.screen = self.value;
              }
            });

            // Connect to brightness property changes - only update slider if not being dragged
            // This handles external changes (e.g., keyboard brightness keys)
            brightness.connect("notify::screen", () => {
              if (!isDragging) {
                const serviceValue = brightness.screen;
                // Only update if difference is significant (prevents micro-adjustments)
                if (Math.abs(self.value - serviceValue) > 0.01) {
                  self.value = serviceValue;
                }
              }
            });
          }}
        />
      </box>
    </box>
  );
}