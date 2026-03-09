import { Gtk } from "ags/gtk4";
import { rawOptions } from "../../../../../services/settings";
import {
  SettingSection,
  SettingToggle,
  SettingSelect,
  SettingNumber,
  SettingDropdown,
  SettingDivider,
} from "../../../components/settings/SComponents";

/**
 * BarSettings - Configure bar appearance and behavior
 */
export function BarSettings() {
  return (
    <scrolledwindow
      cssClasses={["settings-category-scroll"]}
      vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
      hscrollbarPolicy={Gtk.PolicyType.NEVER}
    >
      <box
        cssClasses={["settings-category-content", "bar-settings"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={24}
      >
        {/* Position & Style Section */}
        <SettingSection
          title="Position & Style"
          description="Configure where and how the bar appears"
        >
          <SettingSelect
            label="Bar Position"
            description="Choose where the bar is located on your screen"
            value={rawOptions["bar.position"].accessor}
            options={[
              { label: "Top", value: "top" as const },
              { label: "Bottom", value: "bottom" as const },
            ]}
            onChange={(value) => (rawOptions["bar.position"].value = value)}
          />

          <SettingSelect
            label="Bar Style"
            description="Select the visual style of the bar"
            value={rawOptions["bar.style"].accessor}
            options={[
              {
                label: "Floating",
                value: "floating" as const,
                description: "Bar floats with margins",
              },
              {
                label: "Expanded",
                value: "expanded" as const,
                description: "Bar spans full width",
              },
            ]}
            onChange={(value) => (rawOptions["bar.style"].value = value)}
          />
        </SettingSection>

        <SettingDivider />

        {/* Margins Section */}
        <SettingSection
          title="Margins"
          description="Adjust spacing around the bar"
        >
          <SettingNumber
            label="Top Margin"
            value={rawOptions["bar.margins.top"].accessor}
            min={0}
            max={20}
            step={1}
            suffix="px"
            onChange={(value) => (rawOptions["bar.margins.top"].value = value)}
          />

          <SettingNumber
            label="Bottom Margin"
            value={rawOptions["bar.margins.bottom"].accessor}
            min={0}
            max={20}
            step={1}
            suffix="px"
            onChange={(value) => (rawOptions["bar.margins.bottom"].value = value)}
          />

          <SettingNumber
            label="Left Margin"
            value={rawOptions["bar.margins.left"].accessor}
            min={0}
            max={40}
            step={2}
            suffix="px"
            onChange={(value) => (rawOptions["bar.margins.left"].value = value)}
          />

          <SettingNumber
            label="Right Margin"
            value={rawOptions["bar.margins.right"].accessor}
            min={0}
            max={40}
            step={2}
            suffix="px"
            onChange={(value) => (rawOptions["bar.margins.right"].value = value)}
          />
        </SettingSection>

        <SettingDivider />

        {/* Audio Visualizer Section */}
        <SettingSection
          title="Audio Visualizer"
          description="Configure CAVA visualization on the bar"
        >
          <SettingToggle
            label="Enable Visualizer"
            description="Show audio visualization on the bar"
            value={rawOptions["bar.cava.enabled"].accessor}
            onChange={(value) => (rawOptions["bar.cava.enabled"].value = value)}
          />

          <SettingDropdown
            label="Visualizer Style"
            description="Choose the visualization style"
            value={rawOptions["bar.cava.style"].accessor}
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
            onChange={(value) => (rawOptions["bar.cava.style"].value = value)}
          />
        </SettingSection>

        <SettingDivider />

        {/* Modules Section */}
        <SettingSection
          title="Modules"
          description="Enable or disable bar components"
        >
          <SettingToggle
            label="Time"
            description="Show current time and date"
            value={rawOptions["bar.modules.time.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.time.enabled"].value = value)
            }
          />

          <SettingToggle
            label="CPU Monitor"
            description="Display CPU usage"
            value={rawOptions["bar.modules.cpu.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.cpu.enabled"].value = value)
            }
          />

          <SettingToggle
            label="Memory Monitor"
            description="Display memory usage"
            value={rawOptions["bar.modules.mem.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.mem.enabled"].value = value)
            }
          />

          <SettingToggle
            label="Network Monitor"
            description="Show network activity"
            value={rawOptions["bar.modules.net.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.net.enabled"].value = value)
            }
          />

          <SettingToggle
            label="Window Clients"
            description="Display active window clients"
            value={rawOptions["bar.modules.clients.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.clients.enabled"].value = value)
            }
          />

          <SettingToggle
            label="Workspaces"
            description="Show workspace indicator"
            value={rawOptions["bar.modules.workspaces.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.workspaces.enabled"].value = value)
            }
          />

          <SettingToggle
            label="System Tray"
            description="Display system tray icons"
            value={rawOptions["bar.modules.systray.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.systray.enabled"].value = value)
            }
          />

          <SettingToggle
            label="Media Player"
            description="Show media player controls"
            value={rawOptions["bar.modules.media.enabled"].accessor}
            onChange={(value) =>
              (rawOptions["bar.modules.media.enabled"].value = value)
            }
          />
        </SettingSection>
      </box>
    </scrolledwindow>
  );
}
