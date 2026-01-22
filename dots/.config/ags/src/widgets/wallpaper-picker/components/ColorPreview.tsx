import { Gtk, Gdk } from "ags/gtk4";
import { createBinding, createState, With } from "ags";
import { getWallpaperStore, THEME_SCHEME_OPTIONS } from "../../../services/wallpaper";
import { execAsync } from "ags/process";
import Gio from "gi://Gio";
import GLib from "gi://GLib";

const SWATCHES_PER_ROW = 5;
const COLORS_PER_SCHEME = 10;

// Material Design 3 color keys to extract
const MATERIAL_COLOR_KEYS = [
    "primary",
    "secondary",
    "tertiary",
    "error",
    "primary_container",
    "secondary_container",
    "tertiary_container",
    "error_container"
];

export function ColorPreview() {
    const store = getWallpaperStore();
    
    const currentScheme = createBinding(store, "manualScheme");
    const currentWallpaper = createBinding(store, "currentWallpaperPath");
    
    // State for current scheme colors (from matugen JSON)
    const [activeSchemeColors, setActiveSchemeColors] = createState<string[]>([]);
    
    // State for preview colors 
    const [previewColors, setPreviewColors] = createState<string[]>([]);

    //  * Read colors from matugen-generated JSON
    const readMatugenColors = async (): Promise<string[]> => {
        try {
            const jsonPath = `${GLib.get_home_dir()}/.cache/lunar/colors.json`;
            
            // Check if file exists
            if (!GLib.file_test(jsonPath, GLib.FileTest.EXISTS)) {
                console.warn("Matugen colors.json not found");
                return [];
            }

            const file = Gio.File.new_for_path(jsonPath);
            const [, contents] = await file.load_contents(null);
            const decoder = new TextDecoder();
            const jsonString = decoder.decode(contents);
            const json = JSON.parse(jsonString);
            
            // Extract colors from the JSON structure
            const colors: string[] = [];
            
            // Handle both possible matugen JSON structures
            // Structure 1: colors.KEY.dark or colors.KEY.light
            if (json.colors) {
                for (const key of MATERIAL_COLOR_KEYS) {
                    if (json.colors[key]) {
                        const colorValue = json.colors[key];
                        // If it's an object with dark/light variants, get dark
                        if (typeof colorValue === 'object' && colorValue.dark) {
                            colors.push(colorValue.dark);
                        } else if (typeof colorValue === 'string') {
                            // If it's directly a color string
                            colors.push(colorValue);
                        }
                    }
                }
            } else {
                // Fallback: try direct color access
                for (const key of MATERIAL_COLOR_KEYS) {
                    if (json[key] && typeof json[key] === 'string') {
                        colors.push(json[key]);
                    }
                }
            }

            return colors.slice(0, COLORS_PER_SCHEME);
        } catch (error) {
            console.warn("Failed to read matugen colors:", error);
            return [];
        }
    };

    
    // Extract preview colors using ImageMagick     
    const extractPreviewColors = async (wallpaperPath: string): Promise<string[]> => {
        try {
            const result = await execAsync([
                "convert",
                wallpaperPath,
                "-resize", "100x100",
                "-colors", "6",
                "-unique-colors",
                "-depth", "8",
                "txt:-"
            ]);

            const hexRegex = /#[0-9A-Fa-f]{6}/g;
            const matches = result.match(hexRegex);
            
            if (matches) {
                const uniqueColors = [...new Set(matches)];
                return uniqueColors.slice(0, 6);
            }
            return [];
        } catch (error) {
            console.warn("Preview color extraction failed:", error);
            return [];
        }
    };



    // Extract colors after wallpaper is set
    const extractColors = async (wallpaperPath: string) => {
        if (!wallpaperPath) return;

        console.log(`🎨 Loading colors for: ${wallpaperPath}`);

        // 1. Quick preview colors from ImageMagick
        const preview = await extractPreviewColors(wallpaperPath);
        setPreviewColors(preview);
        console.log(`Preview colors: ${preview.join(', ')}`);

        // 2. Read matugen colors for active scheme
        const matugenColors = await readMatugenColors();
        setActiveSchemeColors(matugenColors);
        console.log(`Active scheme colors: ${matugenColors.length} colors`);
    };

    // Watch for wallpaper SET
    currentWallpaper.subscribe(() => {
        const path = currentWallpaper.peek();
        if (path) {
            // Delay to let matugen finish
            setTimeout(() => extractColors(path), 500);
        }
    });

    // Copy color to clipboard
    const copyColorToClipboard = (color: string) => {
        const display = Gdk.Display.get_default();
        if (display) {
            const clipboard = display.get_clipboard();
            clipboard.set(color);
            console.log(`📋 Copied: ${color}`);
        }
    };

    // Create color grid for a scheme
    const createColorGrid = (colors: string[]) => {
        const rows: string[][] = [];
        for (let i = 0; i < colors.length; i += SWATCHES_PER_ROW) {
            rows.push(colors.slice(i, i + SWATCHES_PER_ROW));
        }
        return rows;
    };



    // Get scheme label from value
    const getSchemeLabel = (schemeValue: string): string => {
        const option = THEME_SCHEME_OPTIONS.find(opt => opt.value === schemeValue);
        return option?.label || "Auto";
    };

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
                {/* Custom Scheme Dropdown with Popover */}
                <box cssClasses={["scheme-selector"]} valign={Gtk.Align.CENTER}>
                    <Gtk.MenuButton
                        cssClasses={["scheme-menu-button"]}
                        $={(self) => {
                            const popover = new Gtk.Popover();
                            popover.set_autohide(true);
                            
                            const popoverBox = (
                                <scrolledwindow
                                    cssClasses={["schemes-scroll"]}
                                    vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
                                    hscrollbarPolicy={Gtk.PolicyType.NEVER}
                                    propagateNaturalHeight={true}
                                    maxContentHeight={400}
                                    minContentWidth={280}
                                >
                                    <With value={activeSchemeColors}>
                                        {(colors: string[]) => (
                                            <box
                                                cssClasses={["schemes-container"]}
                                                orientation={Gtk.Orientation.VERTICAL}
                                                spacing={12}
                                            >
                                                {THEME_SCHEME_OPTIONS
                                                    .filter(opt => opt.value !== "auto")
                                                    .map((scheme) => (
                                                        <With value={currentScheme}>
                                                            {(current: string) => {
                                                                const isCurrentScheme = current === scheme.value;
                                                                // Only show colors for active scheme
                                                                const schemeColors = isCurrentScheme ? colors : [];

                                                                return (
                                                                    <box
                                                                        cssClasses={
                                                                            isCurrentScheme 
                                                                                ? ["scheme-section", "active"]
                                                                                : ["scheme-section"]
                                                                        }
                                                                        orientation={Gtk.Orientation.VERTICAL}
                                                                        spacing={8}
                                                                    >
                                                                        {/* Scheme Header */}
                                                                        <button
                                                                            cssClasses={["scheme-header"]}
                                                                            onClicked={() => {
                                                                                store.setManualScheme(scheme.value);
                                                                                popover.popdown();
                                                                            }}
                                                                        >
                                                                            <box spacing={8} halign={Gtk.Align.START}>
                                                                                {isCurrentScheme && (
                                                                                    <box
                                                                                        cssClasses={["active-indicator"]}
                                                                                        widthRequest={4}
                                                                                        heightRequest={16}
                                                                                    />
                                                                                )}
                                                                                <label
                                                                                    cssClasses={["scheme-name"]}
                                                                                    label={`${scheme.label}`}
                                                                                />
                                                                            </box>
                                                                        </button>

                                                                        {/* Color Grid (only for active scheme) */}
                                                                        {schemeColors.length > 0 && (
                                                                            <box
                                                                                cssClasses={["color-grid"]}
                                                                                orientation={Gtk.Orientation.VERTICAL}
                                                                                spacing={6}
                                                                            >
                                                                                {createColorGrid(schemeColors).map((row) => (
                                                                                    <box
                                                                                        cssClasses={["color-row"]}
                                                                                        spacing={6}
                                                                                        halign={Gtk.Align.START}
                                                                                    >
                                                                                        {row.map((color) => (
                                                                                            <button
                                                                                                cssClasses={["color-swatch-btn"]}
                                                                                                onClicked={() => copyColorToClipboard(color)}
                                                                                                tooltipText={`${color}\ncopy`}
                                                                                            >
                                                                                                <box
                                                                                                    cssClasses={["color-swatch"]}
                                                                                                    widthRequest={32}
                                                                                                    heightRequest={32}
                                                                                                    css={`background-color: ${color};`}
                                                                                                />
                                                                                            </button>
                                                                                        ))}
                                                                                    </box>
                                                                                ))}
                                                                            </box>
                                                                        )}
                                                                    </box>
                                                                );
                                                            }}
                                                        </With>
                                                    ))}
                                            </box>
                                        )}
                                    </With>
                                </scrolledwindow>
                            ) as Gtk.Widget;
                            
                            popover.set_child(popoverBox);
                            self.set_popover(popover);
                        }}
                    >
                        <box spacing={8}>
                            <label label={currentScheme.as(getSchemeLabel)} />
                            <image iconName={"pan-down-symbolic"} cssClasses={["scheme-arrow"]} />
                        </box>
                    </Gtk.MenuButton>
                </box>
                
                {/* Preview Color Swatches (6 horizontal) */}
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
                                widthRequest={28}
                                heightRequest={28}
                                css={previewColors.as(colors => `
                                    margin-left: 4px;
                                    background-color: ${colors[index] || "transparent"};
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