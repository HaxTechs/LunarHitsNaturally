import GLib from "gi://GLib?version=2.0";
import { Option } from "./options";
import { ConfigManager } from "./manager";

// Helper to create options easily
function opt<T>(initialValue: T, config?: { useCache?: boolean }): Option<T> {
  return new Option(initialValue, config);
}

const optionsSchema = {
  // BAR OPTIONS
  "bar.position": opt<"top" | "bottom">("top"),
  "bar.style": opt<"floating" | "expanded">("floating"),
  
  // BAR MARGINS
  "bar.margins.top": opt(4),
  "bar.margins.bottom": opt(4),
  "bar.margins.left": opt(8),
  "bar.margins.right": opt(8),

  // BAR CAVA OPTIONS
  "bar.cava.enabled": opt(true),
  "bar.cava.style": opt<
    | "catmull_rom"
    | "smooth"
    | "rounded"
    | "bars"
    | "jumping_bars"
    | "dots"
    | "circular"
    | "particles"
    | "wave_particles"
    | "waterfall"
    | "mesh"
  >("smooth"),

  // MEDIA PLAYER CAVA OPTIONS
  "media.cava.enabled": opt(true),
  "media.cava.style": opt<
    | "catmull_rom"
    | "smooth"
    | "rounded"
    | "bars"
    | "jumping_bars"
    | "dots"
    | "circular"
    | "particles"
    | "wave_particles"
    | "waterfall"
    | "mesh"
  >("catmull_rom"),

  // BAR MODULES OPTIONS
  "bar.modules.time.enabled": opt(true),
  "bar.modules.cpu.enabled": opt(true),
  "bar.modules.mem.enabled": opt(true),
  "bar.modules.net.enabled": opt(true),
  "bar.modules.clients.enabled": opt(true),
  "bar.modules.workspaces.enabled": opt(true),
  "bar.modules.systray.enabled": opt(true),
  "bar.modules.media.enabled": opt(true),

  // APPS
  "app.terminal": opt("kitty"),
  "app.browser": opt("firefox"),
  "app.file-manager": opt("nautilus"),
  "app.power-menu": opt("wlogout"),

  // COMMAND CENTER
  "command-center.blur": opt(true),
};

// Initialize config manager
const CONFIG_PATH = `${GLib.get_user_config_dir()}/ags/config.json`;
const configManager = new ConfigManager(CONFIG_PATH, optionsSchema);

// Export the raw schema for direct access
export const rawOptions = optionsSchema;

// Create a simpler proxy that just returns the Option's accessor
const options = new Proxy(optionsSchema, {
  get(target, prop: string) {
    const option = target[prop as keyof typeof optionsSchema];
    if (!option) return undefined;
    
    // Return the reactive accessor directly
    return option.accessor;
  },
}) as unknown as {
  [K in keyof typeof optionsSchema]: typeof optionsSchema[K]["accessor"];
};

// Exports
export default options;
export { configManager };
export type { Option };
