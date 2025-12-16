import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";
import { WallpaperCoordinator } from "../../../services/wallpaper";

interface ColorPreviewProps {
  coordinator: WallpaperCoordinator;
}

/**
 * ColorPreview - Display dominant colors from selected wallpaper
 */
export function ColorPreview({ coordinator }: ColorPreviewProps) {
  return (
    <box
      cssClasses={["color-preview"]}
      spacing={8}
      visible={createBinding(coordinator, "previewColors").as(colors => colors.length > 0)}
    >
      <box
      cssClasses={["cContainer"]}
      >
      <label cssClasses={["color-label"]} label="Colors:  " />
      
      <box cssClasses={["color-swatches"]} spacing={6}>
        {/* render static slots and show/hide them */}
        {Array.from({ length: 6 }).map((_, index) => (
          <box
            cssClasses={["color-swatch"]}
            widthRequest={32}
            heightRequest={32}
            visible={createBinding(coordinator, "previewColors").as(
              colors => index < colors.length
            )}
            css={createBinding(coordinator, "previewColors").as(colors => {
              const color = colors[index] || "#000000";
              return `
                background-color: ${color};
                border-radius: 8px;
                border: 2px solid rgba(255, 255, 255, 0.1);
                transition: all 200ms;
              `;
            })}
            tooltipText={createBinding(coordinator, "previewColors").as(
              colors => colors[index] || ""
            )}
          />
        ))}
        </box>
      </box>
    </box>
  );
}