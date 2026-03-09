import { Gtk } from "ags/gtk4";
import { rawOptions } from "../../../../../services/settings";
import {
  SettingSection,
  SettingToggle,
  SettingDropdown,
  SettingDivider,
} from "../../../components/settings/SComponents";


export function AppearanceSettings() {
  return (
    <scrolledwindow
      cssClasses={["settings-category-scroll"]}
      vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
      hscrollbarPolicy={Gtk.PolicyType.NEVER}
    >
      <box
        cssClasses={["settings-category-content", "appearance-settings"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={24}
      >
        {/* Media Player Visualizer */}
        <SettingSection
          title="Media Player"
          description="Configure media player visualization and appearance"
        >
          <SettingToggle
            label="Enable Visualizer"
            description="Show audio visualization in media player"
            value={rawOptions["media.cava.enabled"].accessor}
            onChange={(value) => (rawOptions["media.cava.enabled"].value = value)}
          />

          <SettingDropdown
            label="Visualizer Style"
            description="Choose the visualization style for media player"
            value={rawOptions["media.cava.style"].accessor}
            options={[
              { label: "Smooth", value: "smooth" as const },
              { label: "Catmull Rom", value: "catmull_rom" as const },
              { label: "Bars", value: "bars" as const },
              { label: "Jumping Bars", value: "jumping_bars" as const },
              { label: "Dots", value: "dots" as const },
              { label: "Circular", value: "circular" as const },
              { label: "Particles", value: "particles" as const },
              { label: "Wave Particles", value: "wave_particles" as const },
              { label: "Waterfall", value: "waterfall" as const },
              { label: "Mesh", value: "mesh" as const },
            ]}
            onChange={(value) => (rawOptions["media.cava.style"].value = value)}
          />
        </SettingSection>

        <SettingDivider />

        {/* Command Center */}
        <SettingSection
          title="Command Center"
          description="Customize the command center appearance"
        >
          <SettingToggle
            label="Blur Effect"
            description="Enable background blur for command center"
            value={rawOptions["command-center.blur"].accessor}
            onChange={(value) =>
              (rawOptions["command-center.blur"].value = value)
            }
          />
        </SettingSection>

        <SettingDivider />

        {/* Wallpaper Engine */}
        <SettingSection
          title="Wallpaper Engine"
          description="Theme generation and wallpaper features"
        >
          <box
            cssClasses={["appearance-info-box"]}
            orientation={Gtk.Orientation.VERTICAL}
            spacing={12}
          >
            <label
              cssClasses={["appearance-info-title"]}
              label="Automatic Theme Generation"
              xalign={0}
            />
            <label
              cssClasses={["appearance-info-text"]}
              label="Themes are automatically generated from your wallpaper using Material Design 3 color extraction. Navigate to the Wallpapers page to select and apply wallpapers."
              wrap
              xalign={0}
            />
            <box cssClasses={["appearance-info-features"]} spacing={8}>
              <label label="✓ Color Extraction" />
              <label label="✓ Dynamic Theming" />
              <label label="✓ Material Design 3" />
            </box>
          </box>
        </SettingSection>

        <SettingDivider />

        {/* Future Customization Options */}
        <SettingSection
          title="Advanced Customization"
          description="Additional appearance options (Coming Soon)"
        >
          <box
            cssClasses={["appearance-placeholder"]}
            orientation={Gtk.Orientation.VERTICAL}
            spacing={12}
            halign={Gtk.Align.CENTER}
            valign={Gtk.Align.CENTER}
          >
            <label cssClasses={["appearance-placeholder-icon"]} label="🎨" />
            <label
              cssClasses={["appearance-placeholder-text"]}
              label="More customization options coming soon!"
              wrap
            />
            <box cssClasses={["appearance-planned-features"]} orientation={Gtk.Orientation.VERTICAL} spacing={6}>
              <label label="• Custom color schemes" />
              <label label="• Font customization" />
              <label label="• Animation controls" />
              <label label="• Transparency settings" />
            </box>
          </box>
        </SettingSection>
      </box>
    </scrolledwindow>
  );
}
