import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import Wp from "gi://AstalWp";
import Brightness from "../../../utils/brightness";
import { Icon } from "../../../global/components/Icon";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";

const ICON_PATH = "src/global/assets/svg/Qs";
const volume_svg = `${ICON_PATH}/volume.svg`;
const microphone_svg = `${ICON_PATH}/mic.svg`;
const brightness_svg = `${ICON_PATH}/brightness.svg`;

export function Sliders() {
  const VOLUME_HINT = "Output Volume";
  const MIC_HINT = "Input Volume";
  const BRIGHTNESS_HINT = "Brightness";
  const speaker = Wp.get_default()!.audio.defaultSpeaker;
  const microphone = Wp.get_default()!.get_default_microphone();
  const brightness = Brightness.get_default();

  return (
    <box cssClasses={["sliders"]} orientation={Gtk.Orientation.VERTICAL}>
      {/* Volume Slider */}
      <box cssClasses={["volume", "slider-row"]}>
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint(VOLUME_HINT)}
          onLeave={() => clearActionHoverHint(VOLUME_HINT)}
        />
        <button cssClasses={["slider-icon-button"]}>
          <image
            iconName={"volume-symbolic"}
            pixelSize={18}
            cssClasses={["slider-icon"]} />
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
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint(MIC_HINT)}
          onLeave={() => clearActionHoverHint(MIC_HINT)}
        />
        <button cssClasses={["slider-icon-button"]}>
          <image
            iconName={"mic-symbolic"}
            pixelSize={18}
            cssClasses={["slider-icon"]} />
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
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint(BRIGHTNESS_HINT)}
          onLeave={() => clearActionHoverHint(BRIGHTNESS_HINT)}
        />
        <button cssClasses={["slider-icon-button"]}>
          <image
            iconName={"brightness-symbolic"}
            pixelSize={18}
            cssClasses={["slider-icon"]}
          />
        </button>
        <slider
          cssClasses={["slider"]}
          value={createBinding(brightness, "screen")}
          min={0.01}
          max={1}
          valign={Gtk.Align.CENTER}
          hexpand
          $={(self) => {
            // Update brightness on value change
            self.connect("value-changed", () => {
              brightness.screen = self.value;
            });

            // Connect to brightness property changes
            brightness.connect("notify::screen", () => {
              const serviceValue = brightness.screen;
              // Only update if difference is significant (prevents micro-adjustments)
              if (Math.abs(self.value - serviceValue) > 0.01) {
                self.value = serviceValue;
              }
            });
          }}
        />
      </box>
    </box>
  );
}
