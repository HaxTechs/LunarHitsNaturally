import GLib from "gi://GLib?version=2.0";
import GLibUnix from "gi://GLibUnix?version=2.0";
import { Option } from "./options";

export interface OptionsSchema {
  [key: string]: Option<any>;
}

export class ConfigManager<T extends OptionsSchema> {
  private options: T;
  private configPath: string;
  private saveTimeout: number | null = null;
  private SAVE_DEBOUNCE_MS = 250;

  constructor(configPath: string, options: T) {
    this.configPath = configPath;
    this.options = options;

    // Load initial values from disk
    this.load();

    // Setup auto-save on changes (debounced)
    this.setupAutoSave();

    // Flush pending changes when the process is terminated/restarted.
    this.setupShutdownHandlers();
  }

  private load(): void {
    try {
      if (!GLib.file_test(this.configPath, GLib.FileTest.EXISTS)) {
        console.log(`[Config] No existing config at ${this.configPath}, using defaults`);
        return;
      }

      const [success, contents] = GLib.file_get_contents(this.configPath);
      if (!success) {
        console.error("[Config] Failed to read config file");
        return;
      }

      const decoder = new TextDecoder("utf-8");
      const text = decoder.decode(contents);
      const data = JSON.parse(text);

      Object.entries(data).forEach(([key, value]) => {
        if (this.options[key]) {
          this.options[key].value = value;
        }
      });

      console.log("[Config] Loaded configuration successfully");
    } catch (error) {
      console.error("[Config] Error loading config:", error);
    }
  }

  private save(): void {
    try {
      // Build JSON object from options that should be cached
      const data: Record<string, any> = {};
      
      Object.entries(this.options).forEach(([key, option]) => {
        if (!option.config.useCache) {
          data[key] = option.value;
        }
      });

      const json = JSON.stringify(data, null, 2);

      // Ensure directory exists
      const dir = GLib.path_get_dirname(this.configPath);
      if (!GLib.file_test(dir, GLib.FileTest.EXISTS)) {
        GLib.mkdir_with_parents(dir, 0o755);
      }

      // Write to file
      GLib.file_set_contents(this.configPath, json);
      console.log("[Config] Saved configuration");
    } catch (error) {
      console.error("[Config] Error saving config:", error);
    }
  }

  private setupAutoSave(): void {
    // Listen to all options for changes
    Object.values(this.options).forEach((option) => {
      option.connect("changed", () => {
        this.debouncedSave();
      });
    });
  }

  private setupShutdownHandlers(): void {
    const flush = () => {
      this.saveNow();
      return GLib.SOURCE_CONTINUE;
    };

    // Common signals used when restarting AGS from scripts/systemd.
    GLibUnix.signal_add_full(GLib.PRIORITY_DEFAULT, 2, flush);  // SIGINT
    GLibUnix.signal_add_full(GLib.PRIORITY_DEFAULT, 15, flush); // SIGTERM
  }

  private debouncedSave(): void {
    // Clear existing timeout
    if (this.saveTimeout !== null) {
      GLib.source_remove(this.saveTimeout);
    }

    // Schedule save after debounce period
    this.saveTimeout = GLib.timeout_add(GLib.PRIORITY_DEFAULT, this.SAVE_DEBOUNCE_MS, () => {
      this.save();
      this.saveTimeout = null;
      return GLib.SOURCE_REMOVE;
    });
  }

  // Manual save (useful for critical options)
  saveNow(): void {
    if (this.saveTimeout !== null) {
      GLib.source_remove(this.saveTimeout);
      this.saveTimeout = null;
    }
    this.save();
  }

  // Get an option by key
  get<K extends keyof T>(key: K): T[K] {
    return this.options[key];
  }

  // Set an option value
  set<K extends keyof T>(key: K, value: T[K]["value"]): void {
    this.options[key].value = value;
  }
}
