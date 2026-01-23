import { Gtk } from "ags/gtk4";
import { With } from "ags";
import { Icon } from "../../../../global/components/Icon";
import { SettingsNavPillProps } from "./types";


export function SettingsNavPill({
  categories,
  activeCategory,
  onCategoryChange,
}: SettingsNavPillProps) {
  return (
    <box
      cssClasses={["settings-nav-pill-wrapper"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={0}
    >
      {/* Scrollable Pills Container */}
      <scrolledwindow
        cssClasses={["settings-nav-scroll"]}
        hscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
        vscrollbarPolicy={Gtk.PolicyType.NEVER}
      >
        <box
          cssClasses={["settings-nav-pill"]}
          spacing={6}
          homogeneous={false}
          halign={Gtk.Align.CENTER}
        >
          {categories.map((category) => (
            <With value={activeCategory}>
              {(activeCategoryId) => {
                const isActive = activeCategoryId === category.id;

                return (
                  <button
                    cssClasses={[
                      "settings-nav-button",
                      isActive ? "active" : "",
                      `category-${category.id}`,
                    ]}
                    onClicked={() => onCategoryChange(category.id)}
                    tooltipText={category.description}
                  >
                    <box
                      spacing={10}
                      halign={Gtk.Align.CENTER}
                      valign={Gtk.Align.CENTER}
                    >
                      {/* Icon */}
                      <Icon
                        icon={category.icon}
                        size={isActive ? 22 : 20}
                        cssClasses={["settings-nav-icon"]}
                      />

                      {/* Label - shown when active, similar to NavigationPill */}
                      {isActive && (
                        <label
                          cssClasses={["settings-nav-label"]}
                          label={category.label}
                        />
                      )}
                    </box>
                  </button>
                );
              }}
            </With>
          ))}
        </box>
      </scrolledwindow>

      {/* Subtle divider */}
      <box cssClasses={["settings-nav-divider"]} />
    </box>
  );
}