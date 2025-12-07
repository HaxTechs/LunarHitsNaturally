import { Gtk } from "ags/gtk4"; 
import Gdk from 'gi://Gdk'; 

interface IconProps {
  icon: string;       
  size?: number;      
  cssClasses?: string[];
}

export function Icon({ icon, size = 20, cssClasses = [] }: IconProps) {
  return (
    <image
      file={icon}
      pixelSize={size} 
      cssClasses={cssClasses}
    />
  );
}
