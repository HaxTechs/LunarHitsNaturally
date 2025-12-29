import GObject, { register, getter, setter } from "ags/gobject";
import { monitorFile, readFileAsync } from "ags/file";
import { exec, execAsync } from "ags/process";
import { onCleanup } from "ags";

const get = (args: string) => {
  try {
    return Number(exec(`brightnessctl ${args}`));
  } catch {
    return 0;
  }
};

const screen = (() => {
  try {
    return exec(`bash -c "ls -w1 /sys/class/backlight | head -1"`).trim();
  } catch {
    return "";
  }
})();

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
  #screenMonitor: any = null;
  #settingScreen = false;

  constructor() {
    super();
    this.initializeHardware();
  }

  private initializeHardware(): void {
    try {
      this.#hasBacklight = exec(`bash -c "ls /sys/class/backlight"`).length > 0;
      if (!this.#hasBacklight || !screen) {
        console.log("No backlight device found");
        return;
      }

      this.#screenMax = get("max");
      this.#screen = get("get") / this.#screenMax;

      console.log(`Brightness initialized: ${screen}, max: ${this.#screenMax}`);

      this.#screenMonitor = monitorFile(
        `/sys/class/backlight/${screen}/brightness`,
        async (f) => {
          if (this.#settingScreen) return;

          try {
            const v = await readFileAsync(f);
            const newValue = Number(v) / this.#screenMax;
            if (Math.abs(this.#screen - newValue) > 0.001) {
              this.#screen = newValue;
              this.notify("screen");
            }
          } catch (error) {
            console.error("Error reading screen brightness:", error);
          }
        },
      );

      onCleanup(() => {
        this.#screenMonitor?.cancel?.();
      });
    } catch (error) {
      console.error("Error initializing brightness controls:", error);
      this.#hasBacklight = false;
    }
  }

  @getter(Boolean)
  get hasBacklight(): boolean {
    return this.#hasBacklight;
  }

  @getter(Number)
  get screen(): number {
    return this.#screen;
  }

  @setter(Number)
  set screen(percent: number) {
    if (!this.#hasBacklight) return;

    percent = Math.max(0.01, Math.min(1, percent));

    this.#screen = percent;
    this.notify("screen");

    this.#settingScreen = true;
    execAsync(`brightnessctl -d ${screen} set ${Math.floor(percent * 100)}% -q`)
      .then(() => {
        setTimeout(() => (this.#settingScreen = false), 200);
      })
      .catch((error) => {
        console.error("Error setting screen brightness:", error);
        this.#screen = get("get") / this.#screenMax;
        this.notify("screen");
        this.#settingScreen = false;
      });
  }
}