import { Gtk, Gdk } from "ags/gtk4";
import { With } from "ags";
import { Icon } from "../../../global/components/Icon";
import { SearchPillProps } from "../types";

// Icon paths
const ICON_PATH = "src/global/assets/svg/navigation";
const SEARCH_ICON = `${ICON_PATH}/search.svg`;
const CLOSE_ICON = `${ICON_PATH}/close.svg`;

export function SearchPill({ 
  visible, 
  onSearch, 
  placeholder = "Search...",
  coordinator 
}: SearchPillProps) {
  
  // Determine if search is active
  const hasText = coordinator 
    ? coordinator.searchText.as((text: any) => text && text.length > 0)
    : undefined;
   
  return (
    <box 
      cssClasses={hasText 
        ? hasText.as((active: any) => active ? ["search-pill", "active"] : ["search-pill"])
        : ["search-pill"]
      }
      spacing={12}
      halign={Gtk.Align.CENTER}
    >
      {/* Search Icon */}
      <Icon 
        icon={SEARCH_ICON} 
        size={20} 
        cssClasses={["search-icon"]} 
      />

      {/* Separator line */}
      <box 
        cssClasses={["search-separator"]} 
        widthRequest={1}
        heightRequest={20}
      />

      {/* Input Field */}
      <entry
        cssClasses={["search-input"]}
        placeholderText={placeholder}
        hexpand
        onNotify={(self, param) => {
          if (param.name === "text") {
            const text = self.get_text();
            onSearch(text);
            
            if (coordinator) {
              coordinator.setSearchText(text);
            }
          }
        }}
        $={(self) => {
          if (coordinator) {
            coordinator.searchEntry = self;
          }

          if (visible) {
            self.grab_focus();
          }

          const controller = new Gtk.EventControllerKey();
          controller.connect("key-pressed", (_ctrl, keyval, _keycode, _state) => {
            const { KEY_Left, KEY_Right, KEY_h, KEY_l } = Gdk;
            
            if (keyval === KEY_Left || keyval === KEY_Right || 
                keyval === KEY_h || keyval === KEY_l) {
              return false; 
            }
            return false; 
          });
          
          self.add_controller(controller);
        }}
      />

      {/* Clear button */}
      {coordinator ? (
        <With value={coordinator.searchText}>
          {(text: string) =>
            text && text.length > 0 ? (
              <revealer
                transitionType={Gtk.RevealerTransitionType.SLIDE_DOWN}
                revealChild={true}
                transitionDuration={700}
              >
                <button
                  cssClasses={["search-clear"]}
                  onClicked={() => {
                    coordinator.clearSearch();
                    onSearch("");
                  }}
                  tooltipText="Clear search"
                >
                  <Icon 
                    icon={CLOSE_ICON} 
                    size={18} 
                    cssClasses={["clear-icon"]} 
                  />
                </button>
              </revealer>
            ) : (
              <box widthRequest={0} />
            )
          }
        </With>
      ) : null}
    </box>
  );
}