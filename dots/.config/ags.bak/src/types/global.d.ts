// Global Type Definitions

declare module "*.scss" {
  const content: string;
  export default content;
}

declare module "gi://AstalNotifd" {
  export * from "ags/service/notifd";
}

declare module "gi://AstalHyprland" {
  export * from "ags/service/hyprland";
}

declare module "gi://AstalCava" {
  export * from "ags/service/cava";
}
