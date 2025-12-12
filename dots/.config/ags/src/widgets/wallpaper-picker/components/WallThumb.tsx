import { Gtk, Gdk } from "ags/gtk4";
import { createBinding, createState, With } from "ags";
import Pango from "gi://Pango";
import Adw from "gi://Adw?version=1";
import Gio from "gi://Gio";
import { WallpaperCoordinator, WallpaperItem } from "../../../services/wallpaper";
import { getConsistentShape, getShapeCSS } from "../../../utils/thumpnailShapes";

interface WallpaperThumbnailProps {
  wallpaper: WallpaperItem;
  itemIndex: number;
  coordinator: WallpaperCoordinator;
  key?: string;
}

/**
 * WallpaperThumbnail - Individual wallpaper item with lazy-loaded thumbnail
 */
export function WallpaperThumbnail({
  wallpaper,
  itemIndex,
  coordinator,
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
      const tex = await coordinator.getThumbnail(wallpaper.path);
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

  // Determine if selected
  const isSelected = createBinding(coordinator, "selectedIndex").as(
    (idx) => idx === itemIndex
  );

  return (
    <button
      cssClasses={isSelected.as((sel) =>
        sel ? ["wallpaper-thumbnail", "selected"] : ["wallpaper-thumbnail"]
      )}
      onClicked={() => {
        console.log(`📸 Applying wallpaper: ${wallpaper.name}`);
        coordinator.applyWallpaper(wallpaper);
      }}
      $={(self) => {
      const controller = new Gtk.EventControllerMotion();
      controller.connect("enter", () => {
        coordinator.selectedIndex = itemIndex;
        coordinator.updatePreviewColors(wallpaper); 
      });
      self.add_controller(controller);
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
            visible={texture.as(t => t !== null)}
            cssClasses={["thumbnail-image-wrapper"]}
          >
            <With value={texture}>
              {(tex: Gdk.Texture | null) =>
                tex ? (
                  <Adw.Clamp maximumSize={180}>
                    <Gtk.Picture
                      paintable={tex}
                      widthRequest={180}
                      heightRequest={120}
                      cssClasses={["thumbnail-image", `shape-${thumbnailShape}`]}
                      contentFit={Gtk.ContentFit.COVER}
                      css={getShapeCSS(thumbnailShape)}
                    />
                  </Adw.Clamp>
                ) : (
                  <box />
                )
              }
            </With>
          </box>
        </box>

        {/* Color strip */}
        {wallpaper.previewColors && wallpaper.previewColors.length > 0 && (
          <box cssClasses={["thumbnail-color-strip"]} spacing={1}>
            {wallpaper.previewColors.slice(0, 4).map((color: string) => (
              <box
                cssClasses={["thumbnail-color"]}
                css={`
                  background: ${color};
                  min-width: 40px;
                  min-height: 4px;
                  border-radius: 2px;
                `}
              />
            ))}
          </box>
        )}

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