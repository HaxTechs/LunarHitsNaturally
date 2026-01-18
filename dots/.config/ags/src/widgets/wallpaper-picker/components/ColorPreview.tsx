import { Gtk, Gdk } from "ags/gtk4";
import { createBinding, createState } from "ags";
import { getWallpaperStore, THEME_SCHEME_OPTIONS, WallpaperItem } from "../../../services/wallpaper";
import { execAsync } from "ags/process";

export function ColorPreview() {
    const store = getWallpaperStore();
    
    // Get current scheme from store
    const currentScheme = createBinding(store, "manualScheme");
    const currentWallpaper = createBinding(store, "currentWallpaperPath");
    
    // State for extracted colors - show for hovered/selected wallpaper
    const [previewColors, setPreviewColors] = createState<string[]>([]);
    const [currentPreviewPath, setCurrentPreviewPath] = createState<string>("");

    // Extract colors from image
    const extractColors = async (wallpaperPath: string) => {
        if (!wallpaperPath || currentPreviewPath() === wallpaperPath) {
            return; // Don't re-extract if already showing this wallpaper
        }

        setCurrentPreviewPath(wallpaperPath);

        try {
            // Use ImageMagick to extract dominant colors
            const result = await execAsync([
                "convert",
                wallpaperPath,
                "-resize", "100x100",
                "-colors", "6",
                "-unique-colors",
                "-depth", "8",
                "txt:-"
            ]);

            // Parse hex colors from output
            const hexRegex = /#[0-9A-Fa-f]{6}/g;
            const matches = result.match(hexRegex);
            
            if (matches) {
                const uniqueColors = [...new Set(matches)];
                setPreviewColors(uniqueColors.slice(0, 6));
            } else {
                setPreviewColors([]);
            }
        } catch (error) {
            console.warn("Color extraction failed:", error);
            setPreviewColors([]);
        }
    };

    // Watch for current wallpaper changes (when user clicks to set)
    currentWallpaper.subscribe(() => {
        const path = currentWallpaper.peek();
        if (path) {
            extractColors(path);
        }
    });

    // Listen for hover events on wallpaper thumbnails
    // This will be triggered by WallpaperThumbnail component
    store.connect("wallpaper-hover", (_, wallpaper: WallpaperItem) => {
        if (wallpaper && wallpaper.path) {
            extractColors(wallpaper.path);
        }
    });

    return (
        <box
            cssClasses={["color-preview"]}
            halign={Gtk.Align.START}
            overflow={Gtk.Overflow.VISIBLE}
            spacing={8}
        >
            <box 
                cssClasses={["cContainer"]} 
                valign={Gtk.Align.CENTER}
                overflow={Gtk.Overflow.VISIBLE}
                spacing={12}
            >
                {/* Scheme Dropdown */}
                <box cssClasses={["scheme-selector"]} valign={Gtk.Align.CENTER}>
                    <Gtk.DropDown
                        model={Gtk.StringList.new(THEME_SCHEME_OPTIONS.map(opt => opt.label))}
                        selected={currentScheme.as(scheme => 
                            THEME_SCHEME_OPTIONS.findIndex(opt => opt.value === scheme)
                        )}
                        onNotifySelected={({ selected }) => {
                            const selectedScheme = THEME_SCHEME_OPTIONS[selected];
                            if (selectedScheme) {
                                store.setManualScheme(selectedScheme.value);
                            }
                        }}
                        cssClasses={["scheme-dropdown"]}
                        valign={Gtk.Align.CENTER}
                    />
                </box>
                
                {/* Extracted Color Swatches */}
                <box 
                    cssClasses={["color-swatches"]} 
                    spacing={0} 
                    valign={Gtk.Align.CENTER}
                    visible={previewColors.as(colors => colors.length > 0)}
                >
                    {Array.from({ length: 6 }).map((_, index) => (
                        <revealer
                            transitionType={Gtk.RevealerTransitionType.SLIDE_RIGHT}
                            revealChild={previewColors.as(colors => index < colors.length)}
                            transitionDuration={200}
                            overflow={Gtk.Overflow.VISIBLE}
                        >
                            <box
                                cssClasses={["color-swatch"]}
                                widthRequest={32}
                                heightRequest={32}
                                css={previewColors.as(colors => `
                                    margin-left: 4px;
                                    background-color: ${colors[index] || "transparent"};
                                    border-radius: 6px;
                                `)}
                                tooltipText={previewColors.as(colors => colors[index] || "")}
                            />
                        </revealer>
                    ))}
                </box>
            </box>
        </box>
    );
}