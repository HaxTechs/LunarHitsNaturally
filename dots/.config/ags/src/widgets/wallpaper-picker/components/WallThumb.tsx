import { Gtk, Gdk } from "ags/gtk4";
import { createState, With } from "ags";
import Pango from "gi://Pango";
import Adw from "gi://Adw?version=1";
import { WallpaperStore, WallpaperItem } from "../../../services/wallpaper";
import { getConsistentShape, getShapeCSS } from "../../../utils/thumpnailShapes";

interface WallpaperThumbnailProps {
  wallpaper: WallpaperItem;
  store: WallpaperStore;
  key?: string;
}

export function WallpaperThumbnail({
  wallpaper,
  store,
}: WallpaperThumbnailProps) {
  const [texture, setTexture] = createState<Gdk.Texture | null>(null);
  const [isLoading, setIsLoading] = createState<boolean>(true);
  const [hasError, setHasError] = createState<boolean>(false);
  const thumbnailShape = getConsistentShape(wallpaper.id);

  let isLoadingTexture = false;

  /**
   * Load thumbnail asynchronously
   */
  const loadThumbnail = async () => {
    if (isLoadingTexture) return;

    isLoadingTexture = true;
    setIsLoading(true);
    setHasError(false);

    try {
      const tex = await store.getThumbnail(wallpaper.path);
      if (tex) {
        setTexture(tex);
        setHasError(false);
      } else {
        setHasError(true);
      }
    } catch (error) {
      console.error(`Thumbnail load failed for ${wallpaper.name}:`, error);
      setHasError(true);
    } finally {
      setIsLoading(false);
      isLoadingTexture = false;
    }
  };

  /**
   * Handle wallpaper click
   */
  const handleClick = async () => {
    try {
      await store.setWallpaper(wallpaper.file);
    } catch (error) {
      console.error("Failed to set wallpaper:", error);
    }
  };

  return (
    <button
      cssClasses={["wallpaper-thumbnail"]}
      onClicked={handleClick}
      vexpandSet
      $={(self) => {
        // Add hover controller to show colors on hover
        const motionController = new Gtk.EventControllerMotion();
        motionController.connect("enter", () => {
          // Emit hover event so ColorPreview can extract colors
          store.emit("wallpaper-hover", wallpaper);
        });
        self.add_controller(motionController);
      }}
    >
      <box
        orientation={Gtk.Orientation.VERTICAL}
        spacing={6}
        cssClasses={["thumbnail-container"]}
      >
        {/* Thumbnail image area */}
        <box
          cssClasses={["thumbnail-image-box"]}
          onRealize={() => loadThumbnail()}
        >
          {/* Loading state */}
          <box
            visible={isLoading}
            cssClasses={["thumbnail-loading-wrapper"]}
          >
            <Adw.Clamp maximumSize={180}>
              <box
                widthRequest={180}
                heightRequest={120}
                cssClasses={["thumbnail-loading"]}
                halign={Gtk.Align.CENTER}
                valign={Gtk.Align.CENTER}
              >
                <Adw.Spinner />
              </box>
            </Adw.Clamp>
          </box>

          {/* Error state */}
          <box
            visible={hasError}
            cssClasses={["thumbnail-error-wrapper"]}
          >
            <Adw.Clamp maximumSize={180}>
              <box
                widthRequest={180}
                heightRequest={120}
                cssClasses={["thumbnail-error"]}
                orientation={Gtk.Orientation.VERTICAL}
                spacing={4}
                halign={Gtk.Align.CENTER}
                valign={Gtk.Align.CENTER}
              >
                <label label="⚠️" />
                <label label="Load failed" cssClasses={["error-hint"]} />
              </box>
            </Adw.Clamp>
          </box>

          {/* Success state - use With for texture */}
          <box
            visible={texture.as((t) => t !== null)}
            cssClasses={["thumbnail-image-wrapper"]}
          >
            <With value={texture}>
              {(tex: Gdk.Texture | null) =>
                tex ? (
                  <Adw.Clamp maximumSize={180}>
                    <Gtk.Picture
                      paintable={tex}
                      widthRequest={180}
                      heightRequest={180}
                      cssClasses={["thumbnail-image", `shape-${thumbnailShape}`]}
                      contentFit={Gtk.ContentFit.COVER}
                      css={getShapeCSS(thumbnailShape)}
                      valign={Gtk.Align.CENTER}
                      halign={Gtk.Align.CENTER}
                      vexpand
                      hexpand
                    />
                  </Adw.Clamp>
                ) : (
                  <box />
                )
              }
            </With>
          </box>
        </box>

        {/* Wallpaper name */}
        <label
          label={wallpaper.name}
          cssClasses={["thumbnail-name"]}
          ellipsize={Pango.EllipsizeMode.MIDDLE}
          maxWidthChars={18}
          halign={Gtk.Align.CENTER}
        />
      </box>
    </button>
  );
}