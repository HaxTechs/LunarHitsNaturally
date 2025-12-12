/**
 * Thumbnail Shape System - Random M3E shapes for wallpaper previews
 */

export type ThumbnailShape = 
  | "circle"
  | "square" 
  | "arch"
  | "fan"
  | "triangle";

// Map shapes to CSS values from _variables.scss
const SHAPE_MAP: Record<ThumbnailShape, string> = {
  circle: "100%",                  // $shape-circle
  square: "12px",                  // $shape-square-lg
  arch: "16px 16px 8px 8px",      // $shape-arch-md
  fan: "100% 0 0 0",              // $shape-fan-tl
  triangle: "0",                   // Triangle via clip-path
};

// All available shapes
const ALL_SHAPES: ThumbnailShape[] = ["circle", "square", "arch", "fan", "triangle"];

/**
 * Get random shape for a thumbnail
 */
export function getRandomShape(): ThumbnailShape {
  return ALL_SHAPES[Math.floor(Math.random() * ALL_SHAPES.length)];
}

/**
 * Get CSS for a shape
 */
export function getShapeCSS(shape: ThumbnailShape): string {
  const borderRadius = SHAPE_MAP[shape];
  
  if (shape === "triangle") {
    return `
      border-radius: 0;
      clip-path: polygon(50% 0%, 0% 100%, 100% 100%);
    `;
  }
  
  return `border-radius: ${borderRadius};`;
}

/**
 * Get consistent shape for a wallpaper (based on ID/name hash)
 */
export function getConsistentShape(wallpaperId: string): ThumbnailShape {
  // Simple hash function
  let hash = 0;
  for (let i = 0; i < wallpaperId.length; i++) {
    hash = ((hash << 5) - hash) + wallpaperId.charCodeAt(i);
    hash = hash & hash; // Convert to 32bit integer
  }
  
  const index = Math.abs(hash) % ALL_SHAPES.length;
  return ALL_SHAPES[index];
}