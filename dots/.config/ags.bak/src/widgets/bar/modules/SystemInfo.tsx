// src/widgets/bar/modules/SystemInfo.tsx
// LunarHitsNaturally - System Information Indicators

import { Gtk } from "ags/gtk4";
import battery from "gi://AstalBattery";
import network from "gi://AstalNetwork";
import wireplumber from "gi://AstalWp";

function BatteryIndicator() {
  const bat = battery.get_default();

  return (
    <box className="battery" visible={bind(bat, "isPresent")} spacing={4}>
      <icon icon={bind(bat, "batteryIconName")} pixelSize={16} />
      <label
        label={bind(bat, "percentage").as((p) => `${Math.round(p * 100)}%`)}
        className="battery-percentage"
      />
    </box>
  );
}

function NetworkIndicator() {
  const net = network.get_default();

  const getIcon = () => {
    if (net.wifi) {
      return bind(net.wifi, "iconName");
    } else if (net.wired) {
      return "network-wired-symbolic";
    }
    return "network-offline-symbolic";
  };

  return (
    <box className="network" spacing={4}>
      <icon icon={getIcon()} pixelSize={16} />
    </box>
  );
}

function VolumeIndicator() {
  const audio = wireplumber.get_default()?.audio;

  if (!audio?.defaultSpeaker) {
    return <box />;
  }

  const speaker = audio.defaultSpeaker;

  return (
    <box className="volume" spacing={4}>
      <icon
        icon={bind(speaker, "volumeIcon").as((icon) => icon || "audio-volume-muted-symbolic")}
        pixelSize={16}
      />
      <label
        label={bind(speaker, "volume").as((v) => `${Math.round(v * 100)}%`)}
        className="volume-percentage"
      />
    </box>
  );
}

export function SystemInfo() {
  return (
    <box className="system-info" spacing={8}>
      <VolumeIndicator />
      <NetworkIndicator />
      <BatteryIndicator />
    </box>
  );
}