import { Gtk } from "ags/gtk4";
import { createState, With } from "ags";
import { SettingsNavPill } from "../../components/settings/navPill";
import { SettingsCategory, SettingsCategoryId } from "../../components/settings/types";

// Import category pages
import { BarSettings } from "./cats/bar";
import { AppearanceSettings } from "./cats/appearance";
import { AboutSettings } from "./cats/about";


import { ConnectivitySettings } from "./cats/placeholders";
import { DisplaySettings } from "./cats/placeholders";
import { PerformanceSettings } from "./cats/placeholders";
import { InputSettings } from "./cats/placeholders";
import { NotificationsSettings } from "./cats/placeholders";
import { AdvancedSettings } from "./cats/placeholders";

// Icon paths (using existing navigation icons as base)
const ICON_PATH = "src/global/assets/svg";

/**
 * SettingsMain - Main container for settings with category navigation
 */
export function SettingsMain() {
  const [activeCategory, setActiveCategory] = createState<SettingsCategoryId>("bar");

  // Define all settings categories
  const categories: SettingsCategory[] = [
    {
      id: "bar",
      label: "Bar",
      icon: `${ICON_PATH}/navigation/config.svg`,
      description: "Configure bar position, style, and modules",
      component: BarSettings,
    },
    {
      id: "connectivity",
      label: "Connectivity",
      icon: `${ICON_PATH}/wifi/wifi.svg`,
      description: "WiFi, Bluetooth, and audio settings",
      component: ConnectivitySettings,
    },
    {
      id: "appearance",
      label: "Appearance",
      icon: `${ICON_PATH}/navigation/wallpaper.svg`,
      description: "Themes, colors, and visual customization",
      component: AppearanceSettings,
    },
    {
      id: "display",
      label: "Display",
      icon: `${ICON_PATH}/hardware/cpu.svg`, // Using CPU icon as placeholder
      description: "Resolution, scaling, and monitor settings",
      component: DisplaySettings,
    },
    {
      id: "performance",
      label: "Performance",
      icon: `${ICON_PATH}/Qs/performance.svg`,
      description: "Power modes, animations, and resources",
      component: PerformanceSettings,
    },
    {
      id: "input",
      label: "Input",
      icon: `${ICON_PATH}/navigation/keybinds.svg`,
      description: "Keyboard shortcuts and mouse settings",
      component: InputSettings,
    },
    {
      id: "notifications",
      label: "Notifications",
      icon: `${ICON_PATH}/bar/notifications_active.svg`,
      description: "DND, timeouts, and notification settings",
      component: NotificationsSettings,
    },
    {
      id: "advanced",
      label: "Advanced",
      icon: `${ICON_PATH}/navigation/code.svg`,
      description: "Compositor settings and custom scripts",
      component: AdvancedSettings,
    },
    {
      id: "about",
      label: "About",
      icon: `${ICON_PATH}/navigation/settings.svg`,
      description: "System info and credits",
      component: AboutSettings,
    },
  ];

  return (
    <box
      cssClasses={["settings-main"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={0}
      vexpand
      hexpand
    >
      {/* Settings Navigation Pill at the top */}
      <SettingsNavPill
        categories={categories}
        activeCategory={activeCategory}
        onCategoryChange={(categoryId) => setActiveCategory(categoryId)}
      />

      {/* Active Category Content */}
      <box cssClasses={["settings-main-content"]} vexpand hexpand>
        <With value={activeCategory}>
          {(categoryId) => {
            const category = categories.find((c) => c.id === categoryId);
            if (!category) {
              return (
                <box
                  cssClasses={["settings-error"]}
                  halign={Gtk.Align.CENTER}
                  valign={Gtk.Align.CENTER}
                >
                  <label label={`Category not found: ${categoryId}`} />
                </box>
              );
            }

            const CategoryComponent = category.component;
            return <CategoryComponent />;
          }}
        </With>
      </box>
    </box>
  );
}