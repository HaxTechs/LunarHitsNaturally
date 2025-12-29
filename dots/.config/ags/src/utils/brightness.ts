import GObject, { register } from "ags/gobject";
import { monitorFile, readFileAsync } from "ags/file";
import { exec, execAsync } from "ags/process";
import { onCleanup } from "ags";
import GLib from "gi://GLib";

// @ts-expect-error - AGS decorator works at runtime, TypeScript type checking limitation
@register({ GTypeName: "Brightness" })
export default class Brightness extends GObject.Object {
  // @ts-ignore - notify method is provided by GObject at runtime
  notify(property: string): void;
  
  static instance: Brightness;
  static get_default() {
    if (!this.instance) this.instance = new Brightness();
    return this.instance;
  }

  #hasBacklight = false;
  #screenMax = 0;
  #screen = 0;
  #interface = "";
  #screenMonitor: any = null;
  #writeTimeout: number | null = null;

  constructor() {
    super();
    this.initializeHardware();
  }

  private initializeHardware(): void {
    try {
      // Check if backlight exists
      const backlightCheck = exec(`bash -c "ls /sys/class/backlight 2>/dev/null"`);
      if (!backlightCheck || backlightCheck.trim().length === 0) {
        console.log("No backlight device found");
        this.#hasBacklight = false;
        return;
      }

      // Get interface name
      this.#interface = exec(`bash -c "ls -w1 /sys/class/backlight | head -1"`).trim();
      if (!this.#interface) {
        console.log("No backlight interface found");
        this.#hasBacklight = false;
        return;
      }

      // Get max brightness
      this.#screenMax = Number(exec(`brightnessctl -d ${this.#interface} max`));
      if (this.#screenMax === 0) {
        console.log("Invalid max brightness value");
        this.#hasBacklight = false;
        return;
      }

      // Set hasBacklight flag BEFORE reading initial value
      // (readCurrentValue checks this flag)
      this.#hasBacklight = true;

      // Read initial value
      this.readCurrentValue();

      console.log(`Brightness initialized: ${this.#interface}, max: ${this.#screenMax}, current: ${this.#screen}`);

      // Monitor file for external changes (e.g., keyboard brightness keys)
      this.#screenMonitor = monitorFile(
        `/sys/class/backlight/${this.#interface}/brightness`,
        async (f) => {
          try {
            const v = await readFileAsync(f);
            const newValue = Number(v) / this.#screenMax;
            
            // Threshold check prevents reacting to our own writes and infinite loops
            if (Math.abs(this.#screen - newValue) > 0.01) {
              this.#screen = newValue;
              this.notify("screen");
            }
          } catch (error) {
            console.error("Error reading screen brightness from file:", error);
          }
        }
      );

      onCleanup(() => {
        if (this.#writeTimeout !== null) {
          GLib.source_remove(this.#writeTimeout);
          this.#writeTimeout = null;
        }
        this.#screenMonitor?.cancel?.();
      });
    } catch (error) {
      console.error("Error initializing brightness controls:", error);
      this.#hasBacklight = false;
    }
  }

  private readCurrentValue(): void {
    if (!this.#hasBacklight || !this.#interface) return;

    try {
      const current = Number(exec(`brightnessctl -d ${this.#interface} get`));
      const newValue = current / this.#screenMax;
      
      // Threshold check prevents unnecessary updates
      if (Math.abs(this.#screen - newValue) > 0.01) {
        this.#screen = newValue;
        this.notify("screen");
      }
    } catch (error) {
      console.error("Error reading current brightness:", error);
    }
  }

  get hasBacklight(): boolean {
    return this.#hasBacklight;
  }

  get screen(): number {
    return this.#screen;
  }

  set screen(percent: number) {
    if (!this.#hasBacklight) return;

    // Clamp value
    percent = Math.max(0.01, Math.min(1, percent));

    // Skip redundant writes (threshold check prevents jitter)
    if (Math.abs(this.#screen - percent) < 0.01) return;

    // Update local value immediately for responsive UI
    this.#screen = percent;
    this.notify("screen");

    // Debounced write to hardware (reduces rapid writes during slider drag)
    if (this.#writeTimeout !== null) {
      GLib.source_remove(this.#writeTimeout);
    }
    this.#writeTimeout = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 50, () => {
      execAsync(`brightnessctl -d ${this.#interface} set ${Math.floor(percent * 100)}% -q`)
        .catch((error) => {
          console.error("Error setting screen brightness:", error);
          // Revert on error by reading current value
          this.readCurrentValue();
        });
      this.#writeTimeout = null;
      return GLib.SOURCE_REMOVE;
    });
  }
}