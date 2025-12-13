import { Gtk } from "ags/gtk4";
import { Icon } from "../../../global/components/Icon";
import { SearchPillProps } from "../types";

/**
 * SearchPill - Floating search bar above navigation
 */
export function SearchPill({ 
  visible, 
  onSearch, 
  placeholder = "Search..." 
}: SearchPillProps) {
  
  if (!visible) return <box />;
 
  const search_svg = "/home/hax/Documents/Projects/DE/Hyprland/LunarHitsNaturally/dots/.config/ags/src/global/assets/svg/navigation/search.svg";
  const close_svg = "/home/hax/Documents/Projects/DE/Hyprland/LunarHitsNaturally/dots/.config/ags/src/global/assets/svg/navigation/close.svg";
  
  return (
    <box cssClasses={["search-pill"]} spacing={10}>
      {/* Icon */}
      <Icon icon={search_svg} size={20} cssClasses={["search-icon"]} />

      {/* Separator line */}
      <box cssClasses={["search-separator"]} />

      {/* Input */}
      <entry
        cssClasses={["search-input"]}
        placeholderText={placeholder}
        hexpand
        onNotify={(self, param) => {
          // Only update on text property changes
          if (param.name === "text") {
            onSearch(self.get_text());
          }
        }}
        $={(self) => {
          if (visible) self.grab_focus();
        }}
      />

      {/* Clear button */}
      <button
        cssClasses={["search-clear"]}
        onClicked={() => onSearch("")}
        tooltipText="Clear"
      >
        <Icon icon={close_svg} size={18} cssClasses={["clear-icon"]} />
      </button>
    </box>
  );
}
