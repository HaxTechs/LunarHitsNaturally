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


export function SettingsMain() {
  const [activeCategory, setActiveCategory] = createState<SettingsCategoryId>("bar");

  // Define all settings categories
  const categories: SettingsCategory[] = [
    {
      id: "bar",
      label: "Bar",
      icon: "documents-menu-symbolic",
      description: "Configure bar position, style, and modules",
      component: BarSettings,
    },
    {
      id: "connectivity",
      label: "Connectivity",
      icon: "wifi-symbolic",
      description: "WiFi, Bluetooth, and audio settings",
      component: ConnectivitySettings,
    },
    {
      id: "appearance",
      label: "Appearance",
      icon: "preferences-desktop-display-symbolic",
      description: "Themes, colors, and visual customization",
      component: AppearanceSettings,
    },
    {
      id: "display",
      label: "Display",
      icon: "cpu-symbolic", // Using CPU icon as placeholder
      description: "Resolution, scaling, and monitor settings",
      component: DisplaySettings,
    },
    {
      id: "performance",
      label: "Performance",
      icon: "performance-symbolic",
      description: "Power modes, animations, and resources",
      component: PerformanceSettings,
    },
    {
      id: "input",
      label: "Input",
      icon: "keybinds-symbolic",
      description: "Keyboard shortcuts and mouse settings",
      component: InputSettings,
    },
    {
      id: "notifications",
      label: "Notifications",
      icon: "notifications-active-symbolic",
      description: "DND, timeouts, and notification settings",
      component: NotificationsSettings,
    },
    {
      id: "advanced",
      label: "Advanced",
      icon: "code-symbolic",
      description: "Compositor settings and custom scripts",
      component: AdvancedSettings,
    },
    {
      id: "about",
      label: "About",
      icon: "settings-symbolic",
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