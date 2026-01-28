import { Accessor } from "ags";

interface IconProps {
  icon: string | Accessor<string>;
  size?: number;
  cssClasses?: string[] | Accessor<string[]>;
  visible?: boolean | Accessor<boolean>;
}

export function Icon({ 
  icon, 
  size = 20, 
  cssClasses = [], 
  visible = true 
}: IconProps) {
  return (
    <image
      iconName={icon}
      pixelSize={size}
      cssClasses={cssClasses}
      visible={visible}
    />
  );
}