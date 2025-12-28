import { register, property } from "ags/gobject";
import { execAsync } from "ags/process";
import { ClipboardItem } from "./types";
import GObject from "gi://GObject";
import GLib from "gi://GLib";
import Gio from "gi://Gio";

@register()
export class ClipboardCoordinator extends GObject.Object {
  @property(Array) items: ClipboardItem[] = [];
  @property(Array) filteredItems: ClipboardItem[] = [];
  @property(String) searchText: string = "";
  @property(Boolean) isLoading: boolean = false;
  @property(String) errorMessage: string = "";

  private pollInterval: number | null = null;
  private lastItemCount: number = 0;
  private monitor: Gio.FileMonitor | null = null;
  private isDeleting = false;
  private thumbCache = new Map<string, string>();

  

  constructor() {
    super();
    console.log("📋 ClipboardCoordinator initialized (simple mode)");
    this.initialize();
  }

  private async initialize(): Promise<void> {
    // Load initial items
    await this.refresh();
    this.startPolling();
  }

// POLLING MECHANISM
private startPolling(): void {
    const cachePath = GLib.get_user_cache_dir() + "/cliphist/db";
    const file = Gio.File.new_for_path(cachePath);

    try {
        // Monitor the database file for changes
        this.monitor = file.monitor_file(Gio.FileMonitorFlags.NONE, null);
        this.monitor.connect("changed", (m, f, other, eventType) => {
            if (this.isDeleting) return;

            if (eventType === Gio.FileMonitorEvent.CHANGES_DONE_HINT || 
                eventType === Gio.FileMonitorEvent.ATTRIBUTE_CHANGED) {
                console.log("📋 Database file changed, refreshing...");
                this.refresh();
            }
        });
        console.log(`📋 File monitor active on: ${cachePath}`);
    } catch (e) {
        console.error("📋 Monitor failed, falling back to 5s poll", e);
        
        // Fallback
        GLib.timeout_add(GLib.PRIORITY_DEFAULT, 5000, () => {
            this.refresh();
            return true;
        });
    }
}

// REFRESH LOGIC
  async refresh(): Promise<void> {
    this.isLoading = true;
    
    
    try {
      const output = await execAsync(["cliphist", "list"]);
      const lines = output.split("\n").filter(Boolean);

      // No change optimization: update if first change
      if (lines.length === this.lastItemCount && lines[0] === this.items[0]?.content) {
            this.isLoading = false;
            return;
        }

        const recentLines = lines.slice(0, 200);
        const categoryMap = {
          "url": "links",
          "code": "code",
          "email": "email",
          "phone": "phone",
          "long-text": "text",
          "multi-line": "text",
          "text": "text"
        };


      this.items = lines.map((line, index) => {
        // Parse cliphist format: "ID\tPREVIEW"
        const tabIndex = line.indexOf("\t");
        const cliphistId = tabIndex !== -1 ? line.substring(0, tabIndex) : index.toString();
        const preview = tabIndex !== -1 ? line.substring(tabIndex + 1) : line;

        // Detect type
        const isImage = preview.includes("[Binary data") || 
                       preview.includes("[[img]]") ||
                       preview.match(/\.(png|jpg|jpeg|gif|webp)$/i) !== null;

        return {
          id: `clip_${cliphistId}_${Date.now()}`,
          type: isImage ? "image" : "text",
          content: line, 
          preview: preview.trim(),
          timestamp: Date.now() - (index * 1000),
          cliphistId,
          description: this.getContentType(preview),
          size: preview.length,
        };
      });

      this.lastItemCount = this.items.length;
      this.filteredItems = [...this.items];
      console.log(`📋 Loaded ${this.items.length} items from cliphist`);
    } catch (error) {
      console.error("❌ Failed to load from cliphist:", error);
      this.errorMessage = "Failed to load clipboard";
      this.items = [];
      this.setSearchText(this.searchText); 
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * Smart content type detection
   */
  private getContentType(preview: string): string {
    if (preview.match(/^https?:\/\//)) return "url";
    if (preview.match(/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/)) return "email";
    if (preview.match(/^[\+]?[(]?[0-9]{3}[)]?[-\s\.]?[0-9]{3}[-\s\.]?[0-9]{4,6}$/)) return "phone";
    if (preview.match(/^\d+$/)) return "number";
    if (preview.match(/[{}();]/) && preview.split("\n").length > 2) return "code";
    if (preview.length >= 200) return "long-text";
    if (preview.split("\n").length > 3) return "multi-line";
    return "text";
  }

  /**
   * Search/filter items
   */
  setSearchText(query: string): void {
    this.searchText = query;
    
    if (!query.trim()) {
      this.filteredItems = [...this.items];
    } else {
      const lowerQuery = query.toLowerCase();
      this.filteredItems = this.items.filter((item) =>
        item.preview.toLowerCase().includes(lowerQuery) ||
        item.description?.toLowerCase().includes(lowerQuery)
      );
    }
  }

  async getThumbnail(id: string): Promise<string> {
    if (this.thumbCache.has(id)) return this.thumbCache.get(id)!;

    const tmpPath = `/tmp/clip_${id}.png`;
    try {
        
        await execAsync(['bash', '-c', `cliphist decode ${id} > ${tmpPath}`]);
        this.thumbCache.set(id, tmpPath);
        return tmpPath;
    } catch (e) {
        return "";
    }
}


async copyItem(item: ClipboardItem): Promise<void> {
    try {
        console.log(` Copying item #${item.cliphistId}...`);
        await execAsync([
            "bash", "-c", 
            `printf "%s" "${item.cliphistId}" | cliphist decode | wl-copy`
        ]);
    } catch (error) {
        console.error(" Copy failed:", error);
    }
}


async deleteItem(item: ClipboardItem): Promise<void> {
    try {
      this.isDeleting = true;
        console.log(`🗑️ Optimistically deleting item #${item.cliphistId}`);
      
        // 1. Immediate UI Update: Remove from local arrays first
        this.items = this.items.filter((i) => i.id !== item.id);
        this.filteredItems = this.filteredItems.filter((i) => i.id !== item.id);
        this.lastItemCount = this.items.length;
        

        await execAsync(["cliphist", "delete", item.cliphistId!]);

        setTimeout(() => { this.isDeleting = false; }, 500);


    } catch (error) {
      this.isDeleting = false;
        console.error(" Delete failed:", error);
      this.refresh(); // 
    }
}

  /**
   * Clear all history
   */
  async clearAll(): Promise<void> {
    try {
      console.log("🗑️ Clearing all clipboard history...");

      await execAsync(["cliphist", "wipe"]);

      this.items = [];
      this.filteredItems = [];
      this.lastItemCount = 0;

      console.log("✅ All cleared");
    } catch (error) {
      console.error("❌ Failed to clear:", error);
    }
  }

  /**
   * Get all items
   */
  getAll(): ClipboardItem[] {
    return this.items;
  }

  /**
   * Get only images
   */
  getImages(): ClipboardItem[] {
    return this.items.filter((item) => item.type === "image");
  }

  /**
   * Cleanup
   */
  dispose(): void {
    if (this.pollInterval !== null) {
      GLib.source_remove(this.pollInterval);
      this.pollInterval = null;
    }
    console.log("📋 ClipboardCoordinator disposed");
  }
}

// Singleton
const instance = new ClipboardCoordinator();

export function getClipboardCoordinator(): ClipboardCoordinator {
  return instance;
}