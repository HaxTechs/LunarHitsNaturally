import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import { getWallpaperStore, THEME_SCHEME_OPTIONS, THEME_MODE_OPTIONS } from "../../../services/wallpaper";

/**
 * Theme Controls - Mode and Scheme selectors with color preview
 */
export function ThemeControls() {
    const store = getWallpaperStore();
    
    const currentScheme = createBinding(store, "manualScheme");
    const currentMode = createBinding(store, "manualMode");

    return (
        <box
            cssClasses={["theme-controls"]}
            orientation={Gtk.Orientation.HORIZONTAL}
            spacing={12}
            halign={Gtk.Align.START}
        >
            {/* Mode Selector (Light/Dark/Auto) */}
            <box cssClasses={["mode-selector"]} spacing={8} valign={Gtk.Align.CENTER}>
                <label 
                    label="Mode:" 
                    cssClasses={["theme-label"]}
                    valign={Gtk.Align.CENTER}
                />
                <Gtk.DropDown
                    model={Gtk.StringList.new(THEME_MODE_OPTIONS.map(opt => opt.label))}
                    selected={currentMode.as(mode => 
                        THEME_MODE_OPTIONS.findIndex(opt => opt.value === mode)
                    )}
                    onNotifySelected={({ selected }) => {
                        const selectedMode = THEME_MODE_OPTIONS[selected];
                        if (selectedMode) {
                            store.setManualMode(selectedMode.value);
                        }
                    }}
                    cssClasses={["mode-dropdown"]}
                    valign={Gtk.Align.CENTER}
                />
            </box>

            {/* Separator */}
            <box
                cssClasses={["separator-vertical"]}
                widthRequest={1}
                heightRequest={24}
                valign={Gtk.Align.CENTER}
            />

            {/* Scheme Selector */}
            <box cssClasses={["scheme-selector"]} spacing={8} valign={Gtk.Align.CENTER}>
                <label 
                    label="Scheme:" 
                    cssClasses={["theme-label"]}
                    valign={Gtk.Align.CENTER}
                />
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
        </box>
    );
}