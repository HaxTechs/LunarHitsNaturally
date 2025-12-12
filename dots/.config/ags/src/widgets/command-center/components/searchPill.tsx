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
  
  // Svg paths
  const search_svg = "src/global/assets/svg/navigation/search.svg";
  const close_svg = "src/global/assets/svg/navigation/close.svg";
  
  return (
    <box cssClasses={["search-pill"]} spacing={8}>
      <Icon icon={search_svg} size={20} cssClasses={["search-icon"]} />
      
      <entry
        cssClasses={["search-input"]}
        placeholderText={placeholder}
        hexpand
        onChanged={(self) => onSearch(self.get_text())}
        $={(self) => {
          // Auto-focus when visible
          if (visible) {
            self.grab_focus();
          }
        }}
      />
      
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