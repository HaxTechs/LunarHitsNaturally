import { Gtk } from "ags/gtk4";
import GLib from "gi://GLib?version=2.0";
import { InfoCard, SettingDivider } from "../../../components/settings/SComponents";


export function AboutSettings() {
  // Get system information
  const hostname = GLib.get_host_name();
  const username = GLib.get_user_name();
  const configDir = GLib.get_user_config_dir();

  return (
    <scrolledwindow
      cssClasses={["settings-category-scroll"]}
      vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
      hscrollbarPolicy={Gtk.PolicyType.NEVER}
    >
      <box
        cssClasses={["settings-category-content", "about-settings"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={24}
      >
        {/* Header Section */}
        <box
          cssClasses={["about-header"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={16}
          halign={Gtk.Align.CENTER}
        >
          <label cssClasses={["about-icon"]} label="✨" />
          <label cssClasses={["about-title"]} label="LunarHitsNaturally" />
          <label
            cssClasses={["about-subtitle"]}
            label="A modern AGS desktop environment"
            wrap
          />
          <label cssClasses={["about-version"]} label="Version 0.0.0" />
        </box>

        <SettingDivider />

        {/* System Information */}
        <InfoCard
          icon="💻"
          title="System"
          items={[
            { label: "Hostname", value: hostname },
            { label: "User", value: username },
            { label: "Shell", value: "Astal GTK4" },
            { label: "Compositor", value: "Hyprland" },
          ]}
        />

        {/* Configuration Information */}
        <InfoCard
          icon="📁"
          title="Configuration"
          items={[
            { label: "Config Directory", value: `${configDir}/ags` },
            { label: "Settings File", value: "lunar-config.json" },
            { label: "Theme System", value: "Material Design 3" },
          ]}
        />

        {/* Features */}
        <InfoCard
          icon="🎯"
          title="Features"
          items={[
            { label: "Command Center", value: "Enabled" },
            { label: "Wallpaper Engine", value: "Enabled" },
            { label: "Theme Analyzer", value: "Enabled" },
            { label: "Audio Visualizer", value: "CAVA" },
          ]}
        />

        {/* Credits */}
        <InfoCard
          icon="❤️"
          title="Credits"
          items={[
            { label: "Built with", value: "AGS (Astal GTK4)" },
            { label: "Design Language", value: "Material Design 3" },
            { label: "Icons", value: "Custom SVG Set" },
            { label: "Maintained by", value: "Community" },
          ]}
        />

        {/* Links Section */}
        <box
          cssClasses={["about-links"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={12}
        >
          <label
            cssClasses={["about-links-title"]}
            label="Resources"
            xalign={0}
          />
          <box cssClasses={["about-link-buttons"]} spacing={8}>
            <button cssClasses={["about-link-button"]}>
              <label label="📚 Documentation" />
            </button>
            <button cssClasses={["about-link-button"]}>
              <label label="🐛 Report Issue" />
            </button>
            <button cssClasses={["about-link-button"]}>
              <label label="⭐ GitHub" />
            </button>
          </box>
        </box>

        {/* License */}
        <box cssClasses={["about-license"]} orientation={Gtk.Orientation.VERTICAL} spacing={8}>
          <label cssClasses={["about-license-title"]} label="License" xalign={0} />
          <label
            cssClasses={["about-license-text"]}
            label="This software is open source and free to use, modify, and distribute."
            wrap
            xalign={0}
          />
        </box>
      </box>
    </scrolledwindow>
  );
}