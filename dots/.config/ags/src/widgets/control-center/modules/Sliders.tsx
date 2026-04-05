import { Gtk } from "ags/gtk4";
import { createBinding, createComputed, onCleanup } from "ags";
import Wp from "gi://AstalWp";
import Brightness from "../../../utils/brightness";
import {
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";
import {
  audioControlBusy,
  bluetoothAudioMode,
  currentMicrophoneEndpoint,
  ensureAudioControls,
  microphoneOptions,
  selectedMicrophoneId,
  selectMicrophoneByIndex,
  switchBluetoothAudioMode,
} from "../../../services/audio/control";

export function Sliders() {
  const VOLUME_HINT = "Output Volume";
  const MIC_HINT = "Input Volume";
  const MIC_SOURCE_HINT = "Microphone Source";
  const BLUETOOTH_MODE_HINT = "Bluetooth Audio Mode";
  const BRIGHTNESS_HINT = "Brightness";
  const speaker = Wp.get_default()!.audio.defaultSpeaker;
  const brightness = Brightness.get_default();
  const selectedMicIndex = createComputed(() => {
    const options = microphoneOptions();
    const selectedId = selectedMicrophoneId();
    const index = options.findIndex((option) => option.id === selectedId);
    return index >= 0 ? index : 0;
  });

  ensureAudioControls();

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
        visible={currentMicrophoneEndpoint.as((microphone) => microphone !== null)}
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
          valign={Gtk.Align.CENTER}
          hexpand
          onChangeValue={(self) => {
            const microphone = currentMicrophoneEndpoint();
            if (microphone) {
              microphone.volume = self.value;
            }
          }}
          $={(self) => {
            let microphoneVolumeSignalId: number | null = null;
            let trackedMicrophone: Wp.Endpoint | null = null;

            const disconnectCurrentMicrophone = () => {
              if (trackedMicrophone && microphoneVolumeSignalId !== null) {
                trackedMicrophone.disconnect(microphoneVolumeSignalId);
              }

              trackedMicrophone = null;
              microphoneVolumeSignalId = null;
            };

            const syncMicrophone = () => {
              disconnectCurrentMicrophone();

              const microphone = currentMicrophoneEndpoint();
              if (!microphone) {
                self.value = 0;
                return;
              }

              trackedMicrophone = microphone;
              self.value = microphone.volume;
              microphoneVolumeSignalId = microphone.connect("notify::volume", () => {
                const nextVolume = microphone.volume;
                if (Math.abs(self.value - nextVolume) > 0.01) {
                  self.value = nextVolume;
                }
              });
            };

            const unsubscribe = currentMicrophoneEndpoint.subscribe(syncMicrophone);
            syncMicrophone();

            onCleanup(() => {
              unsubscribe();
              disconnectCurrentMicrophone();
            });
          }}
        />
      </box>

      <box
        cssClasses={["audio-device-row", "microphone-source-row"]}
        spacing={10}
        visible={microphoneOptions.as((options) => options.length > 0)}
      >
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint(MIC_SOURCE_HINT)}
          onLeave={() => clearActionHoverHint(MIC_SOURCE_HINT)}
        />
        <box cssClasses={["slider-icon-button"]} valign={Gtk.Align.CENTER}>
          <image
            iconName={"audio-input-microphone-symbolic"}
            pixelSize={16}
            cssClasses={["audio-device-glyph"]}
          />
        </box>
        <label
          cssClasses={["audio-device-label"]}
          label="Input"
          valign={Gtk.Align.CENTER}
        />
        <Gtk.DropDown
          cssClasses={["audio-device-dropdown"]}
          hexpand
          valign={Gtk.Align.CENTER}
          sensitive={audioControlBusy.as((busy) => !busy)}
          model={microphoneOptions.as((options) =>
            Gtk.StringList.new(options.map((option) => option.label)),
          )}
          selected={selectedMicIndex}
          onNotifySelected={({ selected }) => {
            selectMicrophoneByIndex(selected);
          }}
        />
      </box>

      <box
        cssClasses={["audio-device-row", "bluetooth-mode-row"]}
        spacing={10}
        visible={bluetoothAudioMode.as((mode) => mode !== "none")}
      >
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint(BLUETOOTH_MODE_HINT)}
          onLeave={() => clearActionHoverHint(BLUETOOTH_MODE_HINT)}
        />
        <box cssClasses={["slider-icon-button"]} valign={Gtk.Align.CENTER}>
          <image
            iconName={"bluetooth-symbolic"}
            pixelSize={16}
            cssClasses={["audio-device-glyph"]}
          />
        </box>
        <label
          cssClasses={["audio-device-label"]}
          label="BT Mode"
          valign={Gtk.Align.CENTER}
        />
        <box
          cssClasses={["audio-mode-buttons"]}
          spacing={6}
          hexpand
          halign={Gtk.Align.END}
        >
          <button
            cssClasses={bluetoothAudioMode.as((mode) =>
              mode === "hifi"
                ? ["audio-mode-button", "active"]
                : ["audio-mode-button"],
            )}
            sensitive={audioControlBusy.as((busy) => !busy)}
            onClicked={() => switchBluetoothAudioMode("hifi")}
          >
            <label label="Hi-Fi" />
          </button>
          <button
            cssClasses={bluetoothAudioMode.as((mode) =>
              mode === "mic"
                ? ["audio-mode-button", "active"]
                : ["audio-mode-button"],
            )}
            sensitive={audioControlBusy.as((busy) => !busy)}
            onClicked={() => switchBluetoothAudioMode("mic")}
          >
            <label label="Mic" />
          </button>
        </box>
      </box>

      {/* Brightness Slider */}
      <box cssClasses={["brightness", "slider-row"]} visible={brightness.hasBrightness}>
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
