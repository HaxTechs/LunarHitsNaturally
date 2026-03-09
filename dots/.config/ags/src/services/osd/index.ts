import { createState } from "ags";
import GLib from "gi://GLib";
import Wp from "gi://AstalWp";
import Network from "gi://AstalNetwork";
import Bluetooth from "gi://AstalBluetooth";
import Brightness from "../../utils/brightness";

export interface OSDPayload {
  label: string;
  icon: string;
  value?: number;
  hasProgress?: boolean;
  timeoutMs?: number;
  shapeClass?: string;
}

const DEFAULT_TIMEOUT_MS = 2000;
const SHAPE_CLASSES = [
  "osd-shape-pill",
  "osd-shape-squircle",
  "osd-shape-cut",
  "osd-shape-blob-a",
  "osd-shape-blob-b",
  "osd-shape-hex",
  "osd-shape-sm-right",
  "osd-shape-sm-left",
] as const;

let lastShapeClass: typeof SHAPE_CLASSES[number] = SHAPE_CLASSES[0];
let hideTimeoutId: number | null = null;
let started = false;
let lastBluetoothDeviceName = "Bluetooth device";
const disconnectors: Array<() => void> = [];

export const [osdVisible, setOsdVisible] = createState(false);
export const [osdLabel, setOsdLabel] = createState("");
export const [osdIcon, setOsdIcon] = createState("preferences-system-symbolic");
export const [osdValue, setOsdValue] = createState(0);
export const [osdHasProgress, setOsdHasProgress] = createState(true);
export const [osdShapeClass, setOsdShapeClass] =
  createState<string>(lastShapeClass);

function clampProgress(value: number): number {
  return Math.max(0, Math.min(1, value));
}

function clearHideTimeout() {
  if (hideTimeoutId !== null) {
    GLib.source_remove(hideTimeoutId);
    hideTimeoutId = null;
  }
}

function scheduleHide(timeoutMs: number) {
  clearHideTimeout();
  hideTimeoutId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, timeoutMs, () => {
    setOsdVisible(false);
    hideTimeoutId = null;
    return GLib.SOURCE_REMOVE;
  });
}

function pickRandomShapeClass(): string {
  const candidates = SHAPE_CLASSES.filter((shape) => shape !== lastShapeClass);
  const randomPool = candidates.length > 0 ? candidates : SHAPE_CLASSES;
  const nextShape =
    randomPool[Math.floor(Math.random() * randomPool.length)] || SHAPE_CLASSES[0];
  lastShapeClass = nextShape;
  return nextShape;
}

function connectSignal(
  target: { connect: (signal: string, callback: () => void) => number; disconnect: (id: number) => void },
  signal: string,
  callback: () => void,
) {
  const id = target.connect(signal, callback);
  disconnectors.push(() => {
    try {
      target.disconnect(id);
    } catch (error) {
      console.warn(`[OSD] Failed to disconnect signal ${signal}:`, error);
    }
  });
}

export function hideOsd() {
  clearHideTimeout();
  setOsdVisible(false);
}

export function showOsd(payload: OSDPayload) {
  const progress = clampProgress(payload.value ?? 0);
  const hasProgress = payload.hasProgress ?? payload.value !== undefined;
  const timeoutMs = payload.timeoutMs ?? DEFAULT_TIMEOUT_MS;
  const shapeClass = payload.shapeClass ?? pickRandomShapeClass();

  setOsdLabel(payload.label);
  setOsdIcon(payload.icon);
  setOsdValue(progress);
  setOsdHasProgress(hasProgress);
  setOsdShapeClass(shapeClass);
  setOsdVisible(true);
  scheduleHide(timeoutMs);
}

function setupAudioHooks() {
  const wp = Wp.get_default();
  const speaker = wp?.audio?.defaultSpeaker;
  const microphone = wp?.get_default_microphone();

  if (speaker) {
    let lastSpeakerVolume = speaker.volume;

    connectSignal(speaker, "notify::volume", () => {
      const currentVolume = speaker.volume;
      if (Math.abs(currentVolume - lastSpeakerVolume) < 0.005) return;

      lastSpeakerVolume = currentVolume;
      showOsd({
        label: "Volume",
        icon: speaker.volumeIcon || "audio-volume-high-symbolic",
        value: currentVolume,
        hasProgress: true,
      });
    });
  }

  if (microphone) {
    let lastMicVolume = microphone.volume;

    connectSignal(microphone, "notify::volume", () => {
      const currentVolume = microphone.volume;
      if (Math.abs(currentVolume - lastMicVolume) < 0.005) return;

      lastMicVolume = currentVolume;
      showOsd({
        label: "Microphone",
        icon: microphone.volumeIcon || "microphone-sensitivity-high-symbolic",
        value: currentVolume,
        hasProgress: true,
      });
    });
  }
}

function setupBrightnessHooks() {
  try {
    const brightness = Brightness.get_default();
    let lastBrightness = brightness.screen;

    connectSignal(brightness, "notify::screen", () => {
      const current = brightness.screen;
      if (Math.abs(current - lastBrightness) < 0.005) return;

      lastBrightness = current;
      showOsd({
        label: "Brightness",
        icon: "display-brightness-symbolic",
        value: current,
        hasProgress: true,
      });
    });
  } catch (error) {
    console.warn("[OSD] Brightness hooks unavailable:", error);
  }
}

function setupWiFiHooks() {
  const network = Network.get_default();
  const wifi = network?.wifi;
  if (!wifi) return;

  let lastEnabled = Boolean(wifi.enabled);
  let lastSsid = wifi.ssid || "";

  connectSignal(wifi, "notify::enabled", () => {
    const enabled = Boolean(wifi.enabled);
    if (enabled === lastEnabled) return;
    lastEnabled = enabled;

    showOsd({
      label: enabled ? "WiFi Enabled" : "WiFi Disabled",
      icon: enabled
        ? "network-wireless-signal-excellent-symbolic"
        : "network-wireless-disabled-symbolic",
      hasProgress: false,
    });
  });

  connectSignal(wifi, "notify::ssid", () => {
    const ssid = wifi.ssid || "";
    if (ssid === lastSsid) return;

    if (ssid) {
      showOsd({
        label: `WiFi: ${ssid}`,
        icon: "network-wireless-signal-excellent-symbolic",
        hasProgress: false,
      });
    } else if (lastSsid) {
      showOsd({
        label: "WiFi disconnected",
        icon: "network-wireless-offline-symbolic",
        hasProgress: false,
      });
    }

    lastSsid = ssid;
  });
}

function setupBluetoothHooks() {
  const bluetooth = Bluetooth.get_default();
  if (!bluetooth) return;

  let lastConnected = Boolean(bluetooth.isConnected);
  let lastPowered = Boolean(bluetooth.isPowered);

  const getConnectedDeviceName = () => {
    const connected = bluetooth.devices?.find((device: any) => device.connected);
    return connected?.name || connected?.address || lastBluetoothDeviceName;
  };

  connectSignal(bluetooth, "notify::is-powered", () => {
    const powered = Boolean(bluetooth.isPowered);
    if (powered === lastPowered) return;
    lastPowered = powered;

    showOsd({
      label: powered ? "Bluetooth Enabled" : "Bluetooth Disabled",
      icon: powered ? "bluetooth-active-symbolic" : "bluetooth-disabled-symbolic",
      hasProgress: false,
    });
  });

  connectSignal(bluetooth, "notify::is-connected", () => {
    const connected = Boolean(bluetooth.isConnected);
    if (connected === lastConnected) return;
    lastConnected = connected;

    if (connected) {
      lastBluetoothDeviceName = getConnectedDeviceName();
      showOsd({
        label: `Connected: ${lastBluetoothDeviceName}`,
        icon: "bluetooth-active-symbolic",
        hasProgress: false,
      });
      return;
    }

    showOsd({
      label: `Disconnected: ${lastBluetoothDeviceName}`,
      icon: "bluetooth-disabled-symbolic",
      hasProgress: false,
    });
  });
}

export function startOsdHooks() {
  if (started) return;
  started = true;

  setupAudioHooks();
  setupBrightnessHooks();
  setupWiFiHooks();
  setupBluetoothHooks();
}

export function stopOsdHooks() {
  clearHideTimeout();
  while (disconnectors.length > 0) {
    const disconnect = disconnectors.pop();
    disconnect?.();
  }
  started = false;
}
