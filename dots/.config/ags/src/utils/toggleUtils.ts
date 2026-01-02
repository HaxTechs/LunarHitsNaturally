/**
 * FIXED Utility functions for toggle components
 * Location: src/utils/toggleUtils.ts
 */

import { exec, execAsync } from "ags/process";
import GLib from "gi://GLib";

/**
 * Check if a process is running by name
 * Uses pgrep which is more reliable than pidof
 */
export function isProcessRunning(processName: string): boolean {
  try {
    const result = exec(`pgrep -x ${processName}`);
    return result.trim().length > 0;
  } catch {
    return false;
  }
}

/**
 * Kill a process by name - IMPROVED with multiple methods
 */
export function killProcess(processName: string): boolean {
  try {
    // Try SIGTERM first (graceful)
    exec(`pkill -TERM ${processName}`);
    
    // Wait a tiny bit to see if it worked
    GLib.usleep(10000); // 100ms
    
    // Check if still running
    if (isProcessRunning(processName)) {
      // Force kill with SIGKILL if still running
      exec(`pkill -KILL ${processName}`);
    }
    
    return true;
  } catch (err) {
    console.error(`Failed to kill process ${processName}:`, err);
    return false;
  }
}

/**
 * Kill all instances of a process - for stubborn processes
 */
export function killAllProcesses(processName: string): boolean {
  try {
    exec(`killall -9 ${processName}`);
    return true;
  } catch (err) {
    console.error(`Failed to killall ${processName}:`, err);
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
  private processCheckInterval: number | null = null;
  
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
   * FIXED: More aggressive process cleanup before starting
   */
  async start(): Promise<boolean> {
    // Kill any existing instances first
    this.stop();
    
    // Wait a moment for cleanup
    await new Promise(resolve => GLib.timeout_add(GLib.PRIORITY_DEFAULT, 200, () => {
      resolve(null);
      return false;
    }));
    
    const command = this.buildCommand();
    console.log(`Starting wlsunset: ${command}`);
    return await startProcess(command);
  }
  
  /**
   * Stop wlsunset
   * FIXED: More aggressive killing strategy
   */
  stop(): boolean {
    console.log("Stopping wlsunset...");
    
    if (!this.isActive()) {
      console.log("wlsunset not running, nothing to stop");
      return true;
    }
    
    // Try multiple kill methods
    let success = false;
    
    // Method 1: pkill with TERM
    try {
      exec("pkill -TERM wlsunset");
      success = true;
    } catch (err) {
      console.warn("pkill -TERM failed:", err);
    }
    
    // Wait a moment
    GLib.usleep(150000); // 150ms
    
    // Method 2: If still running, force kill
    if (this.isActive()) {
      try {
        exec("pkill -KILL wlsunset");
        success = true;
      } catch (err) {
        console.warn("pkill -KILL failed:", err);
      }
    }
    
    // Method 3: If STILL running, use killall
    GLib.usleep(100000); // 100ms
    if (this.isActive()) {
      try {
        exec("killall -9 wlsunset");
        success = true;
      } catch (err) {
        console.warn("killall failed:", err);
      }
    }
    
    // Final check
    GLib.usleep(100000); // 100ms
    const stillRunning = this.isActive();
    
    if (stillRunning) {
      console.error("Failed to stop wlsunset after multiple attempts");
      return false;
    }
    
    console.log("wlsunset stopped successfully");
    return success;
  }
  
  /**
   * Check if wlsunset is running
   * FIXED: Use pgrep for more reliable checking
   */
  isActive(): boolean {
    return isProcessRunning("wlsunset");
  }
}

/**
 * Caffeine Mode Manager
 * FIXED: Optimistic UI updates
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
   * FIXED: More aggressive killing
   */
  enable(): boolean {
    console.log("Enabling caffeine mode...");
    
    if (!isProcessRunning("hypridle")) {
      console.log("hypridle not running, caffeine already active");
      return true;
    }
    
    // Try multiple methods
    let success = false;
    
    try {
      exec("pkill -TERM hypridle");
      success = true;
    } catch {}
    
    GLib.usleep(100000); // 100ms
    
    if (isProcessRunning("hypridle")) {
      try {
        exec("pkill -KILL hypridle");
        success = true;
      } catch {}
    }
    
    console.log("Caffeine mode enabled");
    return success;
  }
  
  /**
   * Disable caffeine mode (start hypridle)
   */
  async disable(): Promise<boolean> {
    console.log("Disabling caffeine mode...");
    
    if (isProcessRunning("hypridle")) {
      console.log("hypridle already running");
      return true;
    }
    
    const success = await startProcess("hypridle");
    console.log("Caffeine mode disabled");
    return success;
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