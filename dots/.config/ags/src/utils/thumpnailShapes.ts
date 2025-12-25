/**
 * Thumbnail Shape System - Random M3E shapes for wallpaper previews
 */

export type ThumbnailShape = 
  | "circle"
  | "square" 
  | "arch"
  | "fan"
  | "pill"
  | "semicircle"
  | "semicircle_right"

// Map shapes to CSS values from _variables.scss
const SHAPE_MAP: Record<ThumbnailShape, string> = {
  circle: "100%",                  // $shape-circle
  square: "20px",                  // $shape-square-lg
  arch: "24px 24px 12px 12px",      // $shape-arch-lg
  fan: "199px 16px 16px 16px",      // $fan-main
  pill: "80%",                   // Just a pill, ags does not seem to support clip path yet
  semicircle: "",
  semicircle_right: "",



};

// All available shapes
const ALL_SHAPES: ThumbnailShape[] = ["circle", "square", "arch", "fan", "pill", "semicircle", "semicircle_right"];


export function getRandomShape(): ThumbnailShape {
  return ALL_SHAPES[Math.floor(Math.random() * ALL_SHAPES.length)];
}


export function getShapeCSS(shape: ThumbnailShape): string {
  const borderRadius = SHAPE_MAP[shape];
  
  return `border-radius: ${borderRadius};`;
}

export function getConsistentShape(wallpaperId: string): ThumbnailShape {
  // Simple hash function
  let hash = 0;
  for (let i = 0; i < wallpaperId.length; i++) {
    hash = ((hash << 5) - hash) + wallpaperId.charCodeAt(i);
    hash = hash & hash; 
  }
  
  const index = Math.abs(hash) % ALL_SHAPES.length;
  return ALL_SHAPES[index];
}