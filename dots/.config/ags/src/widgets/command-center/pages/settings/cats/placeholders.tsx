import { Gtk } from "ags/gtk4";

/**
 * SettingsCategoryPlaceholder - Reusable placeholder for unimplemented categories
 */
function SettingsCategoryPlaceholder({
  icon,
  title,
  description,
  features,
}: {
  icon: string;
  title: string;
  description: string;
  features: string[];
}) {
  return (
    <box
      cssClasses={["settings-category-placeholder"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={24}
      vexpand
      hexpand
      halign={Gtk.Align.CENTER}
      valign={Gtk.Align.CENTER}
    >
      <label cssClasses={["placeholder-icon"]} label={icon} />
      <label cssClasses={["placeholder-title"]} label={title} />
      <label cssClasses={["placeholder-description"]} label={description} wrap />

      <box cssClasses={["placeholder-features"]} orientation={Gtk.Orientation.VERTICAL} spacing={8}>
        <label cssClasses={["placeholder-features-title"]} label="Planned Features:" />
        {features.map((feature) => (
          <label cssClasses={["placeholder-feature-item"]} label={`• ${feature}`} />
        ))}
      </box>

      <box cssClasses={["wip-badge"]}>
        <label label="🚧 Coming Soon" />
      </box>
    </box>
  );
}

/**
 * ConnectivitySettings - WiFi, Bluetooth, Audio (Placeholder)
 */
export function ConnectivitySettings() {
  return (
    <SettingsCategoryPlaceholder
      icon="📡"
      title="Connectivity"
      description="Network and device connection settings"
      features={[
        "WiFi network management",
        "Bluetooth device pairing",
        "Audio input/output selection",
        "Network profiles",
        "VPN configuration",
      ]}
    />
  );
}

/**
 * DisplaySettings - Resolution, Scaling, Multi-monitor (Placeholder)
 */
export function DisplaySettings() {
  return (
    <SettingsCategoryPlaceholder
      icon="🖥️"
      title="Display"
      description="Screen resolution and monitor configuration"
      features={[
        "Resolution settings",
        "Display scaling",
        "Multi-monitor setup",
        "Refresh rate control",
        "Display orientation",
      ]}
    />
  );
}

/**
 * PerformanceSettings - Power, Animations, Resources (Placeholder)
 */
export function PerformanceSettings() {
  return (
    <SettingsCategoryPlaceholder
      icon="⚡"
      title="Performance"
      description="System performance and power management"
      features={[
        "Power mode selection",
        "Animation speed control",
        "Resource usage monitoring",
        "Background process management",
        "Performance profiles",
      ]}
    />
  );
}

/**
 * InputSettings - Keyboard, Mouse (Placeholder)
 */
export function InputSettings() {
  return (
    <SettingsCategoryPlaceholder
      icon="⌨️"
      title="Input"
      description="Keyboard and mouse configuration"
      features={[
        "Custom keyboard shortcuts",
        "Key repeat settings",
        "Mouse sensitivity",
        "Touchpad gestures",
        "Input method selection",
      ]}
    />
  );
}

/**
 * NotificationsSettings - DND, Timeouts, Popups (Placeholder)
 */
export function NotificationsSettings() {
  return (
    <SettingsCategoryPlaceholder
      icon="🔔"
      title="Notifications"
      description="Notification behavior and appearance"
      features={[
        "Do Not Disturb mode",
        "Notification timeout",
        "Popup position",
        "Sound preferences",
        "Per-app notification settings",
      ]}
    />
  );
}

/**
 * AdvancedSettings - Compositor, Scripts (Placeholder)
 */
export function AdvancedSettings() {
  return (
    <SettingsCategoryPlaceholder
      icon="🔧"
      title="Advanced"
      description="Advanced system and compositor settings"
      features={[
        "Hyprland compositor config",
        "Custom startup scripts",
        "Environment variables",
        "Debug options",
        "Configuration backup/restore",
      ]}
    />
  );
}