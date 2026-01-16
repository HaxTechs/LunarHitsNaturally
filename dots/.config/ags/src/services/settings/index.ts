import GLib from "gi://GLib?version=2.0";

// Simple settings store
const SETTINGS_PATH = `${GLib.get_user_config_dir()}/ags/lunar-settings.json`;

interface Settings {
  cava: {
    bar: {
      enabled: boolean;
      style: string;
    };
    media: {
      enabled: boolean;
      style: string;
    };
  };
  bar: {
    position: "top" | "bottom";
    style: "floating" | "expanded";
  };
}

const DEFAULT_SETTINGS: Settings = {
  cava: {
    bar: {
      enabled: false,
      style: "catmull_rom",
    },
    media: {
      enabled: true,
      style: "catmull_rom",
    },
  },
  bar: {
    position: "top",
    style: "floating",
  },
};

// Load, save, and update functions..