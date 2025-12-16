import { Gtk } from "ags/gtk4";
import { createBinding, With } from "ags";
import { WallpaperCoordinator, WallpaperItem } from "../../../services/wallpaper";
import { WallpaperThumbnail } from "./WallThumb";
import { Icon } from "../../../global/components/Icon";

// Icon Paths
const ICON_PATH = "src/global/assets/svg/navigation";
const GAL = `${ICON_PATH}/search.svgs`;

export interface WallpaperGridProps {
  coordinator: WallpaperCoordinator;
}

/**
 * WallpaperGrid - Grid display of wallpaper thumbnails
 */
export function WallpaperGrid({ coordinator }: WallpaperGridProps) {
  return (
  <scrolledwindow
    cssClasses={["wallpaper-scrolled"]}
    hexpand
    vexpand
    vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
    hscrollbarPolicy={Gtk.PolicyType.NEVER}
    $={(self) => {
      coordinator.scrolledWindow = self;
    }}
  >
      <box
        cssClasses={["wallpaper-grid-container"]}
        orientation={Gtk.Orientation.VERTICAL}
        spacing={12}
      >
        {/* Use With component to unwrap the reactive binding - matshell pattern */}
        <With value={createBinding(coordinator, "filteredWallpapers")}>
          {(filtered: WallpaperItem[]) => {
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
                    label="Try a different search or check your wallpaper directories"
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
                      {rowItems.map((wallpaper: WallpaperItem, colIndex: number) => {
                        const itemIndex = startIdx + colIndex;
                        return (
                          <WallpaperThumbnail
                            key={wallpaper.id}
                            wallpaper={wallpaper}
                            itemIndex={itemIndex}
                            coordinator={coordinator}
                          />
                        );
                      })}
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