import { Gtk } from "ags/gtk4";
import { createBinding, createComputed, With, Accessor } from "ags";
import { WallpaperStore, WallpaperItem } from "../../../services/wallpaper";
import { WallpaperThumbnail } from "./WallThumb";
import { Icon } from "../../../global/components/Icon";

// Icon Paths
const ICON_PATH = "src/global/assets/svg/navigation";
const GAL = `${ICON_PATH}/search.svg`;

export interface WallpaperGridProps {
  store: WallpaperStore;
  searchQuery?: Accessor<string>;
}

export function WallpaperGrid({ store, searchQuery }: WallpaperGridProps) {
  // Create a computed value that filters wallpapers based on search query
  const filteredWallpapers = createComputed(() => {
    const wallpapers = createBinding(store, "wallpapers").peek();
    const query = searchQuery ? searchQuery() : "";
    const trimmedQuery = query.toLowerCase().trim();
    
    if (!trimmedQuery) return wallpapers;
    
    return wallpapers.filter((w) =>
      w.name.toLowerCase().includes(trimmedQuery)
    );
  });

  return (
    <scrolledwindow
      cssClasses={["wallpaper-scrolled"]}
      hexpand
      vexpand
      vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
      hscrollbarPolicy={Gtk.PolicyType.NEVER}
    >
      <box
        cssClasses={["wallpaper-grid-container"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={12}
      >
        <With value={filteredWallpapers}>
          {(filtered: WallpaperItem[]) => {
            const currentQuery = searchQuery ? searchQuery() : "";
            
            if (filtered.length === 0) {
              return (
                <box
                  cssClasses={["empty-state"]}
                  orientation={Gtk.Orientation.VERTICAL}
                  spacing={16}
                  vexpand
                  halign={Gtk.Align.CENTER}
                  valign={Gtk.Align.CENTER}
                >
                  <Icon icon={GAL} size={50} cssClasses={["search_brok"]} />
                  <label cssClasses={["empty-title"]} label="No wallpapers found" />
                  <label
                    cssClasses={["empty-hint"]}
                    label={currentQuery
                      ? "Try a different search term"
                      : "Check your wallpaper directories"}
                  />
                </box>
              );
            }

            const ITEMS_PER_ROW = 3;
            const numRows = Math.ceil(filtered.length / ITEMS_PER_ROW);

            return (
              <box
                orientation={Gtk.Orientation.VERTICAL}
                spacing={12}
                cssClasses={["wallpaper-grid"]}
              >
                {Array.from({ length: numRows }, (_, rowIndex) => {
                  const startIdx = rowIndex * ITEMS_PER_ROW;
                  const rowItems = filtered.slice(startIdx, startIdx + ITEMS_PER_ROW);

                  return (
                    <box
                      orientation={Gtk.Orientation.HORIZONTAL}
                      spacing={12}
                      cssClasses={["wallpaper-row"]}
                      halign={Gtk.Align.CENTER}
                    >
                      {rowItems.map((wallpaper: WallpaperItem) => (
                        <WallpaperThumbnail
                          key={wallpaper.id}
                          wallpaper={wallpaper}
                          store={store}
                        />
                      ))}
                    </box>
                  );
                })}
              </box>
            );
          }}
        </With>
      </box>
    </scrolledwindow>
  );
}