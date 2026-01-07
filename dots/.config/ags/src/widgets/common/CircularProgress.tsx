import { Gtk } from "ags/gtk4";
import { createBinding } from "ags";

interface CircularProgressProps {
  percentage: number | ReturnType<typeof createBinding>;
  size?: number;
  children?: JSX.Element;
  bgOpacity?: number;
  fillOpacity?: number;
}

export function CircularProgress({
  percentage,
  size = 24, // Smaller default size
  children,
  bgOpacity = 0.15,
  fillOpacity = 0.8,
}: CircularProgressProps) {
  
  return (
    <overlay>
      <drawingarea
        cssClasses={["circular-progress"]}
        css={`min-width: ${size}px; min-height: ${size}px;`}
        $={(self: Gtk.DrawingArea) => {
          const redraw = () => self.queue_draw();

          if (typeof percentage !== "number") {
            const binding = percentage as any;
            binding.observe?.(redraw) ?? binding.subscribe?.(redraw);
          }

          self.set_draw_func((area, cr, width, height) => {
            const percent = typeof percentage === "number" 
              ? percentage 
              : (percentage as any).get?.() ?? 0;
            
            const centerX = width / 2;
            const centerY = height / 2;
            const radius = Math.min(width, height) / 2;
            
            // Adjust angles: Start from top (-90 degrees)
            const startAngle = -Math.PI / 2; 
            const sweepAngle = percent * 2 * Math.PI;
            
            const styleContext = area.get_style_context();
            const fgColor = styleContext.get_color();
            
            // 1. Draw Background Circle (The "Track")
            cr.arc(centerX, centerY, radius, 0, 2 * Math.PI);
            cr.setSourceRGBA(fgColor.red, fgColor.green, fgColor.blue, bgOpacity);
            cr.fill();
            
            // 2. Draw the Fill Slice
            if (percent > 0) {
              cr.moveTo(centerX, centerY); // Move to center to create the "pie" shape
              cr.arc(centerX, centerY, radius, startAngle, startAngle + sweepAngle);
              cr.lineTo(centerX, centerY); // Line back to center
              cr.setSourceRGBA(fgColor.red, fgColor.green, fgColor.blue, fillOpacity);
              cr.fill();
            }
          });
        }}
      />
      {children && (
        <box
          $type="overlay"
          halign={Gtk.Align.CENTER}
          valign={Gtk.Align.CENTER}
          cssClasses={["progress-child"]}
        >
          {children}
        </box>
      )}
    </overlay>
  );
}