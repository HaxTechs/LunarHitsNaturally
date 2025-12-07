import { Gtk } from "ags/gtk4";
import { createState } from "ags";
import { Icon } from "../../../global/components/Icon";
import GLib from "gi://GLib?version=2.0";

interface PickerTabsProps {
  onTabChange?: (tab: "wallpapers" | "clipboard") => void;
}

const home_dir = GLib.get_home_dir();

// Define Svg paths
const wallpaper_svg = "src/global/assets/svg/wallpaper-picker/wallpaper.svg";
const clipboard_svg = "src/global/assets/svg/wallpaper-picker/clipboard.svg";


export function PickerTabs({ onTabChange }: PickerTabsProps) {
  const [activeTab, setActiveTab] = createState<"wallpapers" | "clipboard">("wallpapers");

  const handleTabClick = (tab: "wallpapers" | "clipboard") => {
    setActiveTab(tab);
    onTabChange?.(tab);
  };

  return (
    <box cssClasses={["picker-tabs"]} spacing={4}>
      {/* Wallpapers Tab */}
      <button
        cssClasses={activeTab.as(tab => 
          tab === "wallpapers" ? ["picker-tab", "active"] : ["picker-tab"]
        )}
        onClicked={() => handleTabClick("wallpapers")}
      >
        <box spacing={8}>
          <Icon icon={wallpaper_svg} size={24} cssClasses={["picker-icon"]} />
          <label label="Wallpapers" />
        </box>
      </button>

      {/* Clipboard Tab (Disabled for now) */}
      <button
        cssClasses={["picker-tab", "disabled"]}
        sensitive={false}
        tooltipText="Coming soon"
      >
        <box spacing={8}>
          <Icon icon={clipboard_svg} size={24} cssClasses={["picker-icon"]} />
          <label label="Clipboard" />
        </box>
      </button>
    </box>
  );
}