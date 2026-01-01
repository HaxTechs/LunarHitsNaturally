import { exec, execAsync } from "ags/process";
import GLib from "gi://GLib";

/**
 * Check if a process is running by name
 */
export function isProcessRunning(processName: string): boolean {
  try {
    exec(`pidof ${processName}`);
    return true;
  } catch {
    return false;
  }
}

/**
 * Kill a process by name
 */
export function killProcess(processName: string): boolean {
  try {
    exec(`pkill ${processName}`);
    return true;
  } catch (err) {
    console.error(`Failed to kill process ${processName}:`, err);
    return false;
  }
}

/**
 * Start a background process
 */
export async function startProcess(command: string): Promise<boolean> {
  try {
    await execAsync(["bash", "-c", `${command} &`]);
    return true;
  } catch (err) {
    console.error(`Failed to start process: ${command}`, err);
    return false;
  }
}

/**
 * Night Light Settings Manager
 */
export class NightLightManager {
  private static instance: NightLightManager;
  private configPath = `${GLib.get_user_config_dir()}/lunar/nightlight.json`;
  
  private constructor() {}
  
  static getInstance(): NightLightManager {
    if (!NightLightManager.instance) {
      NightLightManager.instance = new NightLightManager();
    }
    return NightLightManager.instance;
  }
  
  /**
   * Default settings for wlsunset
   */
  private defaultSettings = {
    lowTemp: 4000,
    highTemp: 6500,
    latitude: null as number | null,
    longitude: null as number | null,
    gamma: 1.0,
  };
  
  /**
   * Load settings from config file
   */
  loadSettings() {
    try {
      const file = GLib.file_get_contents(this.configPath);
      const contents = new TextDecoder().decode(file[1]);
      return JSON.parse(contents);
    } catch {
      return this.defaultSettings;
    }
  }
  
  /**
   * Save settings to config file
   */
  saveSettings(settings: typeof this.defaultSettings) {
    try {
      const dir = GLib.path_get_dirname(this.configPath);
      GLib.mkdir_with_parents(dir, 0o755);
      GLib.file_set_contents(
        this.configPath,
        JSON.stringify(settings, null, 2)
      );
    } catch (err) {
      console.error("Failed to save night light settings:", err);
    }
  }
  
  /**
   * Build wlsunset command with current settings
   */
  buildCommand(): string {
    const settings = this.loadSettings();
    let cmd = "wlsunset";
    
    cmd += ` -t ${settings.lowTemp}`;
    cmd += ` -T ${settings.highTemp}`;
    
    if (settings.latitude !== null && settings.longitude !== null) {
      cmd += ` -l ${settings.latitude}`;
      cmd += ` -L ${settings.longitude}`;
    }
    
    if (settings.gamma !== 1.0) {
      cmd += ` -g ${settings.gamma}`;
    }
    
    return cmd;
  }
  
  /**
   * Start wlsunset with current settings
   */
  async start(): Promise<boolean> {
    const command = this.buildCommand();
    return await startProcess(command);
  }
  
  /**
   * Stop wlsunset
   */
  stop(): boolean {
    return killProcess("wlsunset");
  }
  
  /**
   * Check if wlsunset is running
   */
  isActive(): boolean {
    return isProcessRunning("wlsunset");
  }
}

/**
 * Caffeine Mode Manager
 */
export class CaffeineManager {
  private static instance: CaffeineManager;
  
  private constructor() {}
  
  static getInstance(): CaffeineManager {
    if (!CaffeineManager.instance) {
      CaffeineManager.instance = new CaffeineManager();
    }
    return CaffeineManager.instance;
  }
  
  /**
   * Check if caffeine mode is active (hypridle is stopped)
   */
  isActive(): boolean {
    return !isProcessRunning("hypridle");
  }
  
  /**
   * Enable caffeine mode (stop hypridle)
   */
  enable(): boolean {
    if (isProcessRunning("hypridle")) {
      return killProcess("hypridle");
    }
    return true; // Already enabled
  }
  
  /**
   * Disable caffeine mode (start hypridle)
   */
  async disable(): Promise<boolean> {
    if (!isProcessRunning("hypridle")) {
      return await startProcess("hypridle");
    }
    return true; // Already disabled
  }
  
  /**
   * Toggle caffeine mode
   */
  async toggle(): Promise<boolean> {
    if (this.isActive()) {
      return await this.disable();
    } else {
      return this.enable();
    }
  }
}

/**
 * State persistence utilities
 */
export class ToggleStateManager {
  private static instance: ToggleStateManager;
  private statePath = `${GLib.get_user_config_dir()}/lunar/toggle-states.json`;
  
  private constructor() {}
  
  static getInstance(): ToggleStateManager {
    if (!ToggleStateManager.instance) {
      ToggleStateManager.instance = new ToggleStateManager();
    }
    return ToggleStateManager.instance;
  }
  
  /**
   * Load toggle states from file
   */
  loadStates() {
    try {
      const file = GLib.file_get_contents(this.statePath);
      const contents = new TextDecoder().decode(file[1]);
      return JSON.parse(contents);
    } catch {
      return {
        nightLight: false,
        caffeine: false,
        lastPowerProfile: "balanced",
      };
    }
  }
  
  /**
   * Save toggle states to file
   */
  saveStates(states: Record<string, any>) {
    try {
      const dir = GLib.path_get_dirname(this.statePath);
      GLib.mkdir_with_parents(dir, 0o755);
      GLib.file_set_contents(
        this.statePath,
        JSON.stringify(states, null, 2)
      );
    } catch (err) {
      console.error("Failed to save toggle states:", err);
    }
  }
  
  /**
   * Update a specific toggle state
   */
  updateState(key: string, value: any) {
    const states = this.loadStates();
    states[key] = value;
    this.saveStates(states);
  }
  
  /**
   * Get a specific toggle state
   */
  getState(key: string, defaultValue: any = false): any {
    const states = this.loadStates();
    return states[key] ?? defaultValue;
  }
}

/**
 * Restore toggle states on startup
 */
export async function restoreToggleStates() {
  const stateManager = ToggleStateManager.getInstance();
  const states = stateManager.loadStates();
  
  // Restore Night Light
  if (states.nightLight) {
    const nightLight = NightLightManager.getInstance();
    await nightLight.start();
    console.log("Night Light restored: ON");
  }
  
  // Restore Caffeine Mode
  if (states.caffeine) {
    const caffeine = CaffeineManager.getInstance();
    caffeine.enable();
    console.log("Caffeine mode restored: ON");
  }
  
  // Power profile is managed by power-profiles-daemon, no need to restore
}

/**
 * Utility to send desktop notifications
 */
export function sendNotification(summary: string, body: string, icon?: string) {
  try {
    const cmd = ["notify-send", summary, body];
    if (icon) {
      cmd.push("--icon", icon);
    }
    execAsync(cmd);
  } catch (err) {
    console.error("Failed to send notification:", err);
  }
}

/**
 * Example usage for debugging
 */
export function testToggles() {
  console.log("Testing toggle utilities...");
  
  console.log("hypridle running:", isProcessRunning("hypridle"));
  console.log("wlsunset running:", isProcessRunning("wlsunset"));
  
  const nightLight = NightLightManager.getInstance();
  console.log("Night Light settings:", nightLight.loadSettings());
  console.log("Night Light command:", nightLight.buildCommand());
  
  const caffeine = CaffeineManager.getInstance();
  console.log("Caffeine active:", caffeine.isActive());
  
  const stateManager = ToggleStateManager.getInstance();
  console.log("Toggle states:", stateManager.loadStates());
}