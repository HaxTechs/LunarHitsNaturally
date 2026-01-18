import { Gtk } from "ags/gtk4";
import { createBinding, With, Accessor } from "ags";
import Adw from "gi://Adw?version=1";
import { getWallpaperStore } from "../../../services/wallpaper";
import { WallpaperGrid } from "../../wallpaper-picker/components/pickerGrid";

export interface WallpaperPageProps {
  searchQuery?: Accessor<string>;
}

export function WallpaperPage({ searchQuery }: WallpaperPageProps = {}) {
  const store = getWallpaperStore();

  return (
    <box
      cssClasses={["wallpaper-page", "page"]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
      hexpand
    >
      {/* Wallpaper grid */}
      <box
        cssClasses={["wallpaper-grid-wrapper"]}
        vexpand
        hexpand
      >
        <With value={createBinding(store, "wallpapers")}>
          {(wallpapers) =>
            (wallpapers as Array<unknown>).length === 0 ? (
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
              <WallpaperGrid store={store} searchQuery={searchQuery} />
            )
          }
        </With>
      </box>
    </box>
  );
}