import { Gtk } from "ags/gtk4";
import { createBinding, With } from "ags";
import Adw from "gi://Adw?version=1";
import { getWallpaperCoordinator } from "../../../services/wallpaper";
import { WallpaperGrid } from "../../wallpaper-picker/components/pickerGrid";
import { ColorPreview } from "../../wallpaper-picker/components/ColorPreview";
import { SearchPill } from "../components/searchPill"; // NOW USING SearchPill!

/**
 * WallpaperPage - Complete wallpaper picker integrated into Command Center
 */
export function WallpaperPage() {
  const coordinator = getWallpaperCoordinator();

  return (
    <box
      cssClasses={["wallpaper-page", "page"]}
      orientation={Gtk.Orientation.VERTICAL}
      spacing={12}
      vexpand
      hexpand
      onRealize={async () => {
        // Check if already loaded from cache
        if (coordinator.wallpapers.length === 0 && !coordinator.isLoading) {
          // This will load from cache or scan if needed
          await coordinator.refresh();
        }
      }}
    >
      {/* Error message */}
      <box
        cssClasses={["error-banner"]}
        spacing={8}
        visible={createBinding(coordinator, "errorMessage").as(e => e !== "")}
      >
        <label label="⚠️" />
        <label 
          cssClasses={["error-text"]} 
          label={createBinding(coordinator, "errorMessage")} 
          wrap 
        />
      </box>

      {/* Loading or grid - takes most space */}
      <box vexpand>
        <With value={createBinding(coordinator, "isLoading")}>
          {(loading) =>
            loading ? (
              <box
                cssClasses={["loading-state"]}
                orientation={Gtk.Orientation.VERTICAL}
                spacing={16}
                vexpand
                halign={Gtk.Align.CENTER}
                valign={Gtk.Align.CENTER}
              >
                <Adw.Spinner />
                <label cssClasses={["loading-text"]} label="Loading wallpapers..." />
              </box>
            ) : (
              <WallpaperGrid coordinator={coordinator} />
            )
          }
        </With>
      </box>

      {/* Color preview - centered */}
      <box 
        cssClasses={["wallpaper-preview-section"]}
        halign={Gtk.Align.CENTER}
      >
        <ColorPreview coordinator={coordinator} />
      </box>

      {/* Search pill  */}
      <box 
        cssClasses={["wallpaper-search-section"]}
        halign={Gtk.Align.CENTER}
      >
        <SearchPill 
          visible={true}
          onSearch={(query) => {
          }}
          placeholder="Search wallpapers..."
          coordinator={coordinator} 
        />
      </box>
    </box>
  );
}