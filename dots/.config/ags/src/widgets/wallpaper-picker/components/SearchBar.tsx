import { Gtk } from "ags/gtk4";
import { createBinding, With } from "ags";
import { WallpaperCoordinator } from "../../../services/wallpaper";
import { Gdk } from "ags/gtk4";
import { Icon } from "../../../global/components/Icon";

interface SearchBarProps {
  coordinator: WallpaperCoordinator;
}

const search_svg = "src/global/assets/svg/wallpaper-picker/search.svg";
const refresh_svg = "src/global/assets/svg/wallpaper-picker/refresh.svg";


export function SearchBar({ coordinator }: SearchBarProps) {
  return (
    <box cssClasses={["search-bar"]} spacing={4}>
        <Icon icon={search_svg} size={24} cssClasses={["picker-icon"]} />
      
      <entry
        cssClasses={["search-input"]}
        placeholderText="Search wallpapers..."
        hexpand
        onNotify={(self, param) => {
          // Only update on text property changes
          if (param.name === "text") {
            coordinator.setSearchText(self.get_text());
          }
        }}
        $={(self) => {
          coordinator.searchEntry = self;
          
          const controller = new Gtk.EventControllerKey();
          controller.connect("key-pressed", (_ctrl, keyval, _keycode, _state) => {
            const { KEY_Left, KEY_Right, KEY_h, KEY_l } = Gdk;
            
            // Let arrows pass through to parent for navigation
            if (keyval === KEY_Left || keyval === KEY_Right || 
                keyval === KEY_h || keyval === KEY_l) {
              return false; // Don't handle, let parent handle
            }
            
            return false; // Let entry handle other keys normally
          });
          self.add_controller(controller);
        }}
      />

      {/* Clear button - conditional rendering with With */}
      <With value={createBinding(coordinator, "searchText")}>
        {(text: string) =>
          text && text.length > 0 ? (
            <button
              cssClasses={["search-clear"]}
              onClicked={() => coordinator.clearSearch()}
              tooltipText="Clear search"
            >
            <Icon icon={search_svg} size={24} cssClasses={["picker-icon"]} />
              
            </button>
          ) : (
            <box />
          )
        }
      </With>

      {/* Refresh button */}
      <button
        cssClasses={["search-refresh"]}
        onClicked={() => coordinator.refresh()}
        tooltipText="Refresh wallpapers"
      >
      <Icon icon={refresh_svg} size={24} cssClasses={["material-icon"]} />
      </button>
    </box>
  );
}