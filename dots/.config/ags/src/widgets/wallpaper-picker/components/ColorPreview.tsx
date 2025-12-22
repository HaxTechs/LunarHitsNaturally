import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import { WallpaperCoordinator } from "../../../services/wallpaper";

interface ColorPreviewProps {
    coordinator: WallpaperCoordinator;
}

export function ColorPreview({ coordinator }: ColorPreviewProps) {
    const previewColors = createBinding(coordinator, "previewColors");

    return (
        <box
            cssClasses={["color-preview"]}
            visible={previewColors.as(colors => colors.length > 0)}
            halign={Gtk.Align.START}
            overflow={Gtk.Overflow.VISIBLE}
        >
            <box 
                cssClasses={["cContainer"]} 
                valign={Gtk.Align.CENTER}
                overflow={Gtk.Overflow.VISIBLE}
            >
                <label 
                    cssClasses={["color-label"]} 
                    label="Colors:  " 
                    valign={Gtk.Align.CENTER}
                />
                
                <box cssClasses={["color-swatches"]} spacing={0} valign={Gtk.Align.CENTER}>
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
