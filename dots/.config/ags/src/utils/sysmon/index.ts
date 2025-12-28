import GObject, { register } from "ags/gobject";
import { CpuMonitor } from "./cpuMonitor";
import { MemoryMonitor } from "./memoryMonitor";
import { NetworkMonitor } from "./networkMonitor";

export { ByteFormatter } from "./base";

@register({ GTypeName: "SystemMonitor" })
export default class SystemMonitor extends GObject.Object {
  static instance: SystemMonitor;

  public readonly cpu: CpuMonitor = new CpuMonitor();
  public readonly memory: MemoryMonitor = new MemoryMonitor();
  public readonly network: NetworkMonitor = new NetworkMonitor();

  static get_default(): SystemMonitor {
    return this.instance || (this.instance = new SystemMonitor());
  }

  constructor() {
    super();
    this.initializeAsync();
  }

  private async initializeAsync(): Promise<void> {
    console.log("SystemMonitor: Starting initialization...");

    await Promise.all([
      this.cpu.initialize(),
      this.memory.initialize(),
      this.network.initialize(),
    ]);

    console.log("SystemMonitor: Initialization complete");
  }

  destroy(): void {
    this.cpu.destroy();
    this.memory.destroy();
    this.network.destroy();
  }
}