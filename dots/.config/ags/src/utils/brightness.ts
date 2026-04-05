import GObject, { register } from "ags/gobject";
import { monitorFile, readFileAsync } from "ags/file";
import { exec, execAsync } from "ags/process";
import { onCleanup } from "ags";
import GLib from "gi://GLib";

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
  #backend: "backlight" | "ddcutil" | null = null;
  #screenMax = 0;
  #screen = 0;
  #interface = "";
  #screenMonitor: any = null;
  #writeTimeout: number | null = null;
  #pollTimeout: number | null = null;

  constructor() {
    super();
    this.initializeHardware();
  }

  private initializeHardware(): void {
    onCleanup(() => {
      if (this.#writeTimeout !== null) {
        GLib.source_remove(this.#writeTimeout);
        this.#writeTimeout = null;
      }
      if (this.#pollTimeout !== null) {
        GLib.source_remove(this.#pollTimeout);
        this.#pollTimeout = null;
      }
      this.#screenMonitor?.cancel?.();
    });

    try {
      if (this.initializeBacklight()) {
        return;
      }

      if (this.initializeDdcutil()) {
        return;
      }
    } catch (error) {
      console.error("Error initializing brightness controls:", error);
      this.#hasBacklight = false;
    }
  }

  private initializeBacklight(): boolean {
    if (!GLib.find_program_in_path("brightnessctl")) {
      return false;
    }

    const backlightCheck = exec(`bash -c "ls /sys/class/backlight 2>/dev/null"`);
    if (!backlightCheck || backlightCheck.trim().length === 0) {
      return false;
    }

    this.#interface = exec(`bash -c "ls -w1 /sys/class/backlight | head -1"`).trim();
    if (!this.#interface) {
      return false;
    }

    this.#screenMax = Number(exec(`brightnessctl -d ${this.#interface} max`));
    if (this.#screenMax === 0) {
      return false;
    }

    this.#backend = "backlight";
    this.#screen = Number(exec(`brightnessctl -d ${this.#interface} get`)) / this.#screenMax;
    this.#hasBacklight = true;
    this.readCurrentValue();

    console.log(`Brightness initialized via backlight: ${this.#interface}, max: ${this.#screenMax}, current: ${this.#screen}`);

    this.#screenMonitor = monitorFile(
      `/sys/class/backlight/${this.#interface}/brightness`,
      async (f) => {
        try {
          const v = await readFileAsync(f);
          const newValue = Number(v) / this.#screenMax;

          if (Math.abs(this.#screen - newValue) > 0.01) {
            this.#screen = newValue;
            this.notify("screen");
          }
        } catch (error) {
          console.error("Error reading screen brightness from file:", error);
        }
      }
    );

    return true;
  }

  private initializeDdcutil(): boolean {
    if (!GLib.find_program_in_path("ddcutil")) {
      return false;
    }

    const display = exec(`bash -lc "ddcutil detect --brief 2>/dev/null | sed -n 's/^Display \\([0-9]\\+\\).*/\\1/p' | head -1"`).trim();
    if (!display) {
      return false;
    }

    this.#interface = display;

    const brightness = this.readDdcBrightness();
    if (!brightness) {
      return false;
    }

    this.#backend = "ddcutil";
    this.#screenMax = brightness.max;
    this.#screen = brightness.current / brightness.max;
    this.#hasBacklight = true;

    console.log(`Brightness initialized via ddcutil: display ${this.#interface}, max: ${this.#screenMax}, current: ${this.#screen}`);

    this.#pollTimeout = GLib.timeout_add_seconds(GLib.PRIORITY_DEFAULT, 5, () => {
      this.readCurrentValue();
      return GLib.SOURCE_CONTINUE;
    });

    return true;
  }

  private readDdcBrightness(): { current: number; max: number } | null {
    try {
      const output = exec(`ddcutil getvcp 10 --terse --display ${this.#interface}`);
      const match = output.match(/VCP\s+10\s+C\s+(\d+)\s+(\d+)/);

      if (!match) {
        return null;
      }

      const current = Number(match[1]);
      const max = Number(match[2]);
      if (max <= 0) {
        return null;
      }

      return { current, max };
    } catch (error) {
      console.error("Error reading ddcutil brightness:", error);
      return null;
    }
  }

  private readCurrentValue(): void {
    if (!this.#hasBacklight || !this.#interface) return;

    try {
      let newValue = this.#screen;

      if (this.#backend === "backlight") {
        const current = Number(exec(`brightnessctl -d ${this.#interface} get`));
        newValue = current / this.#screenMax;
      } else if (this.#backend === "ddcutil") {
        const brightness = this.readDdcBrightness();
        if (!brightness) {
          return;
        }

        this.#screenMax = brightness.max;
        newValue = brightness.current / brightness.max;
      }
      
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

  get hasBrightness(): boolean {
    return this.#hasBacklight;
  }

  get screen(): number {
    return this.#screen;
  }

  set screen(percent: number) {
    if (!this.#hasBacklight) return;

    // Clamp value
    percent = Math.max(0.01, Math.min(1, percent));

    // Skip redundant writes to hardware
    if (Math.abs(this.#screen - percent) < 0.01) return;

    this.#screen = percent;
    this.notify("screen");

    // Debounced write to hardware (reduces rapid writes during slider drag)
    if (this.#writeTimeout !== null) {
      GLib.source_remove(this.#writeTimeout);
    }
    this.#writeTimeout = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 50, () => {
      const command = this.#backend === "ddcutil"
        ? `ddcutil setvcp 10 ${Math.round(percent * this.#screenMax)} --noverify --display ${this.#interface}`
        : `brightnessctl -d ${this.#interface} set ${Math.floor(percent * 100)}% -q`;

      execAsync(command)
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
