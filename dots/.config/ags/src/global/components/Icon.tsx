interface IconProps {
  icon: string;
  size?: number;
  cssClasses?: string[];
  visible?: boolean;
}

export function Icon({ icon, size = 20, cssClasses = [], visible = true }: IconProps) {
  return (
    <image
      file={icon}
      pixelSize={size}
      cssClasses={cssClasses}
      visible={visible}
    />
  );
}