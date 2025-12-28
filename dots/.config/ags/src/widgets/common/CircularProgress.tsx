import { Gtk } from "ags/gtk4";
import Gsk from "gi://Gsk";
import { createBinding } from "ags";

interface CircularProgressProps {
  percentage: number | ReturnType<typeof createBinding>;
  radiusFilled?: boolean;
  inverted?: boolean;
  startAt?: number;
  endAt?: number;
  lineWidth?: number;
  lineCap?: Gsk.LineCap;
  size?: number;
  children?: JSX.Element;
}

/**
 * Circular progress bar widget for AGS v2/v3
 * Uses Cairo drawing with createBinding reactivity
 */
export function CircularProgress({
  percentage,
  radiusFilled = false,
  inverted = false,
  startAt = 0,
  endAt = 1,
  lineWidth = 4,
  lineCap = Gsk.LineCap.ROUND,
  size = 40,
  children,
}: CircularProgressProps) {
  
  // Create the drawing area with proper initialization
  const drawingArea = (
    <drawingarea
      cssClasses={["circular-progress"]}
      css={`min-width: ${size}px; min-height: ${size}px;`}
      $={(self: Gtk.DrawingArea) => {
        // Redraw function
        const redraw = () => self.queue_draw();

        // Subscribe to binding changes
        if (typeof percentage !== "number") {
          const binding = percentage as any;
          if (binding.observe) {
            binding.observe(redraw);
          } else if (binding.subscribe) {
            binding.subscribe(redraw);
          }
        }

        // Set up the drawing function
        self.set_draw_func((area, cr, width, height) => {
          // Resolve the current percentage value
          const percent = typeof percentage === "number" 
            ? percentage 
            : (percentage as any).get?.() ?? 0;
          
          const centerX = width / 2;
          const centerY = height / 2;
          const radius = Math.min(width, height) / 2 - lineWidth / 2;
          
          // Calculate angles (in radians)
          const startAngle = startAt * 2 * Math.PI;
          const sweepAngle = (endAt - startAt) * 2 * Math.PI;
          const progressAngle = inverted 
            ? startAngle + sweepAngle * (1 - percent)
            : startAngle + sweepAngle * percent;
          
          // Set line properties
          cr.setLineWidth(lineWidth);
          cr.setLineCap(lineCap);
          
          // Get color from CSS theme
          const styleContext = area.get_style_context();
          const fgColor = styleContext.get_color();
          
          // Optional: Draw filled background circle
          if (radiusFilled) {
            cr.arc(centerX, centerY, radius - lineWidth / 2, 0, 2 * Math.PI);
            cr.setSourceRGBA(fgColor.red, fgColor.green, fgColor.blue, 0.1);
            cr.fill();
          }
          
          // Draw the progress arc
          cr.arc(
            centerX,
            centerY,
            radius,
            inverted ? progressAngle : startAngle,
            inverted ? startAngle + sweepAngle : progressAngle
          );
          
          cr.setSourceRGBA(fgColor.red, fgColor.green, fgColor.blue, 0.8);
          cr.stroke();
        });
      }}
    />
  ) as Gtk.DrawingArea;

  // If children provided, overlay them on top
  if (children) {
    return (
      <overlay>
        {drawingArea}
        <box
          $type="overlay"
          halign={Gtk.Align.CENTER}
          valign={Gtk.Align.CENTER}
        >
          {children}
        </box>
      </overlay>
    );
  }

  return drawingArea;
}