import { Gtk } from "ags/gtk4";
import { createBinding, With } from "ags";
import Adw from "gi://Adw?version=1";
import { getWallpaperCoordinator } from "../../../services/wallpaper";
import { WallpaperGrid } from "../../wallpaper-picker/components/pickerGrid";


export function WallpaperPage() {
  const coordinator = getWallpaperCoordinator();
    
  // Force refresh if needed
  setTimeout(async () => {
    if (coordinator.wallpapers.length === 0) {
      await coordinator.refresh();
    }
  }, 1000);

  return (
    <box
      cssClasses={["wallpaper-page", "page"]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
      hexpand
    >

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

      <box
        cssClasses={["wallpaper-grid-wrapper"]}
        vexpand
        hexpand
      >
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
    </box>
  );
}