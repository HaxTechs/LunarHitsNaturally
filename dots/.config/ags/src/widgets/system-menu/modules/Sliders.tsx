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
          onChangeValue={(self) => {
            brightness.screen = self.value;
          }}
          min={0.01}
          valign={Gtk.Align.CENTER}
          hexpand
        />
      </box>
    </box>
  );
}