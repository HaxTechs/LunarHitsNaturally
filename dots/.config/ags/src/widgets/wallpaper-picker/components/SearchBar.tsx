import { Gtk } from "ags/gtk4";
import { createBinding, With } from "ags";
import { WallpaperCoordinator } from "../../../services/wallpaper";

interface SearchBarProps {
  coordinator: WallpaperCoordinator;
}

/**
 * SearchBar - Input field for filtering wallpapers
 */
export function SearchBar({ coordinator }: SearchBarProps) {
  return (
    <box cssClasses={["search-bar"]} spacing={8}>
      <label cssClasses={["search-icon"]} label="🔍" />
      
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
          
          // Prevent left/right arrows from being captured by entry
          const controller = new Gtk.EventControllerKey();
          controller.connect("key-pressed", (_ctrl, keyval, _keycode, state) => {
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

      {/* Clear button - use With for conditional rendering */}
      <With value={createBinding(coordinator, "searchText")}>
        {(text: string) =>
          text && text.length > 0 ? (
            <button
              cssClasses={["search-clear"]}
              onClicked={() => coordinator.clearSearch()}
              tooltipText="Clear search"
            >
              <label label="✕" />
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
        <label label="🔄" />
      </button>
    </box>
  );
}

// Import Gdk for key constants
import { Gdk } from "ags/gtk4";