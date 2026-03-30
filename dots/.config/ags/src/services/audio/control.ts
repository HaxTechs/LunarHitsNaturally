import { createState } from "ags";
import { execAsync } from "ags/process";
import GLib from "gi://GLib";
import Wp from "gi://AstalWp";

const AUDIO_DOCTOR_SCRIPT = `${GLib.get_home_dir()}/.config/hypr/hyprland/scripts/audio-doctor.sh`;

export interface MicrophoneOption {
  id: number;
  label: string;
  description: string;
  isBluetooth: boolean;
  endpoint: Wp.Endpoint;
}

export type BluetoothAudioMode = "none" | "hifi" | "mic";

export const [microphoneOptions, setMicrophoneOptions] = createState<
  MicrophoneOption[]
>([]);
export const [selectedMicrophoneId, setSelectedMicrophoneId] = createState(0);
export const [currentMicrophoneEndpoint, setCurrentMicrophoneEndpoint] =
  createState<Wp.Endpoint | null>(null);
export const [bluetoothAudioMode, setBluetoothAudioMode] =
  createState<BluetoothAudioMode>("none");
export const [audioControlBusy, setAudioControlBusy] = createState(false);

let started = false;
let refreshTimeoutId: number | null = null;

function isBluetoothEndpoint(endpoint: Wp.Endpoint | null | undefined): boolean {
  if (!endpoint) return false;

  const signature = `${endpoint.path || ""} ${endpoint.name || ""}`.toLowerCase();
  return signature.includes("bluez_") || signature.includes("bluez.");
}

function formatEndpointLabel(endpoint: Wp.Endpoint): string {
  const description = endpoint.description?.trim();
  if (description) return description;

  const name = endpoint.name?.trim();
  if (name) return name;

  return `Input ${endpoint.id}`;
}

function refreshAudioState() {
  const wp = Wp.get_default();
  const audio = wp?.audio;

  if (!wp || !audio) {
    setMicrophoneOptions([]);
    setSelectedMicrophoneId(0);
    setCurrentMicrophoneEndpoint(null);
    setBluetoothAudioMode("none");
    return;
  }

  const microphones = (audio.get_microphones() || audio.microphones || []).filter(
    (endpoint): endpoint is Wp.Endpoint => endpoint !== null,
  );
  const speakers = (audio.get_speakers() || audio.speakers || []).filter(
    (endpoint): endpoint is Wp.Endpoint => endpoint !== null,
  );

  const nextOptions = microphones.map((endpoint) => ({
    id: endpoint.id,
    label: formatEndpointLabel(endpoint),
    description: endpoint.description || endpoint.name || "",
    isBluetooth: isBluetoothEndpoint(endpoint),
    endpoint,
  }));

  const defaultMicrophone = audio.get_default_microphone() || audio.defaultMicrophone;
  const hasBluetoothMicrophone = nextOptions.some((option) => option.isBluetooth);
  const hasBluetoothSpeaker = speakers.some((endpoint) =>
    isBluetoothEndpoint(endpoint),
  );

  setMicrophoneOptions(nextOptions);
  setSelectedMicrophoneId(defaultMicrophone?.id ?? nextOptions[0]?.id ?? 0);
  setCurrentMicrophoneEndpoint(defaultMicrophone ?? nextOptions[0]?.endpoint ?? null);
  setBluetoothAudioMode(
    hasBluetoothMicrophone ? "mic" : hasBluetoothSpeaker ? "hifi" : "none",
  );
}

function scheduleRefresh(delayMs = 400) {
  if (refreshTimeoutId !== null) {
    GLib.source_remove(refreshTimeoutId);
  }

  refreshTimeoutId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, delayMs, () => {
    refreshAudioState();
    refreshTimeoutId = null;
    return GLib.SOURCE_REMOVE;
  });
}

function connectSignal(
  target: { connect: (signal: string, callback: () => void) => number },
  signal: string,
  callback: () => void,
) {
  target.connect(signal, callback);
}

export function ensureAudioControls() {
  if (started) return;

  const wp = Wp.get_default();
  if (!wp) return;

  started = true;
  refreshAudioState();

  connectSignal(wp, "ready", refreshAudioState);
  connectSignal(wp, "notify::connected", refreshAudioState);

  const audio = wp.audio;
  if (!audio) return;

  connectSignal(audio, "notify::microphones", refreshAudioState);
  connectSignal(audio, "notify::speakers", refreshAudioState);
  connectSignal(audio, "notify::default-microphone", refreshAudioState);
  connectSignal(audio, "microphone-added", refreshAudioState);
  connectSignal(audio, "microphone-removed", refreshAudioState);
  connectSignal(audio, "speaker-added", refreshAudioState);
  connectSignal(audio, "speaker-removed", refreshAudioState);
}

export function selectMicrophoneByIndex(index: number) {
  const option = microphoneOptions()[index];
  if (!option) return;

  option.endpoint.set_is_default(true);
  setSelectedMicrophoneId(option.id);
  setCurrentMicrophoneEndpoint(option.endpoint);
  scheduleRefresh(200);
}

export async function switchBluetoothAudioMode(
  nextMode: Exclude<BluetoothAudioMode, "none">,
) {
  if (audioControlBusy()) return;

  setAudioControlBusy(true);

  const command = nextMode === "mic" ? "bt-mic" : "bt-hifi";

  try {
    await execAsync(["bash", "-lc", `${AUDIO_DOCTOR_SCRIPT} ${command}`]);
    scheduleRefresh(1200);
  } catch (error) {
    console.error(`[AudioControls] Failed to switch bluetooth mode: ${command}`, error);
  } finally {
    setAudioControlBusy(false);
  }
}
