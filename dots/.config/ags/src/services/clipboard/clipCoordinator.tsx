import GObject from "gi://GObject";
import { execAsync } from "ags/process";
import { ClipboardItem } from "./types";
import { ClipboardCache } from "./clipboardCache";
import { ClipboardMonitor } from "./clipboardMonitor";

export class ClipboardCoordinator extends GObject.Object {
  static {
    GObject.registerClass(
      {
        GTypeName: "ClipboardCoordinator",
        Properties: {
          items: GObject.ParamSpec.jsobject(
            "items",
            "items",
            "All clipboard items",
            GObject.ParamFlags.READWRITE,
            
          ),
          filteredItems: GObject.ParamSpec.jsobject(
            "filteredItems",
            "filteredItems",
            "Filtered clipboard items",
            GObject.ParamFlags.READWRITE,
            
          ),
          searchText: GObject.ParamSpec.string(
            "searchText",
            "searchText",
            "Current search query",
            GObject.ParamFlags.READWRITE,
            ""
          ),
          isLoading: GObject.ParamSpec.boolean(
            "isLoading",
            "isLoading",
            "Loading state",
            GObject.ParamFlags.READWRITE,
            false
          ),
          selectedIndex: GObject.ParamSpec.int(
            "selectedIndex",
            "selectedIndex",
            "Currently selected item index",
            GObject.ParamFlags.READWRITE,
            0,
            999,
            0
          ),
          errorMessage: GObject.ParamSpec.string(
            "errorMessage",
            "errorMessage",
            "Error message",
            GObject.ParamFlags.READWRITE,
            ""
          ),
        },
      },
      this
    );
  }

  // Properties
  items: ClipboardItem[] = [];
  filteredItems: ClipboardItem[] = [];
  searchText: string = "";
  isLoading: boolean = false;
  selectedIndex: number = 0;
  errorMessage: string = "";

  // Services
  private cache: ClipboardCache;
  private monitor: ClipboardMonitor;
  private maxItems: number = 100;

  constructor() {
    super();

    console.log("ClipboardCoordinator initialized");

    this.cache = new ClipboardCache();
    this.monitor = new ClipboardMonitor((item) => this.onNewClipboardItem(item));

    this.initialize();
  }

  /**
   * Initialize clipboard service
   */

  private async initialize(): Promise<void> {
    try {
      // Load cached items
      this.items = await this.cache.load();

      // Clean up old items
      this.items = await this.cache.cleanup(this.items);

      // Sort by timestamp (newest first)
      this.items.sort((a, b) => b.timestamp - a.timestamp);

      // Limit to max items
      if (this.items.length > this.maxItems) {
        this.items = this.items.slice(0, this.maxItems);
      }

      this.filteredItems = this.items;
      this.notify("items");
      this.notify("filteredItems");

      console.log(` Loaded ${this.items.length} clipboard items from cache`);

      // Start monitoring for new clipboard items
      await this.monitor.start();

      // Save cleaned cache
      await this.cache.save(this.items);
    } catch (error) {
      console.error("[ClipboardCoordinator] Initialization failed:", error);
      this.errorMessage = "Failed to initialize clipboard";
      this.notify("errorMessage");
    }
  }

  /**
   * Called when new clipboard item is detected
   */
  private async onNewClipboardItem(item: ClipboardItem): Promise<void> {
    try {
      // Check if item already exists (by content)
      const exists = this.items.some((existing) =>
        existing.content === item.content
      );

      if (exists) {
        console.log("[ClipboardCoordinator] Item already exists, skipping");
        return;
      }

      this.items.unshift(item);

      // Limit to max items
      if (this.items.length > this.maxItems) {
        const removed = this.items.pop();
        // TODO: Delete removed item's files
      }

      // Re-filter if search active
      if (this.searchText.trim()) {
        this.filterItems(this.searchText);
      } else {
        this.filteredItems = this.items;
        this.notify("filteredItems");
      }

      this.notify("items");

      // Save to cache
      await this.cache.save(this.items);

      console.log(`[ClipboardCoordinator] New item added: ${item.type}`);
    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to add new item:", error);
    }
  }


  getAll(): ClipboardItem[] {
    return this.items;
  }


  getImages(): ClipboardItem[] {
    return this.items.filter((item) => item.type === "image");
  }


  setSearchText(query: string): void {
    this.searchText = query;
    this.notify("searchText");
    this.filterItems(query);
  }

  private filterItems(query: string): void {
    if (!query.trim()) {
      this.filteredItems = this.items;
    } else {
      const lowerQuery = query.toLowerCase();
      this.filteredItems = this.items.filter((item) =>
        item.content.toLowerCase().includes(lowerQuery) ||
        item.description?.toLowerCase().includes(lowerQuery)
      );
    }

    this.notify("filteredItems");
    this.selectedIndex = 0;
    this.notify("selectedIndex");
  }


  async copyItem(item: ClipboardItem): Promise<void> {
    try {
      if (item.type === "text") {
        // Use cliphist to copy back
        const escapedContent = item.content.replace(/'/g, "'\"'\"'");
        await execAsync([
          "bash",
          "-c",
          `printf '%s' '${escapedContent}' | wl-copy`,
        ]);
        console.log("[ClipboardCoordinator] Copied text to clipboard");
      } else if (item.type === "image") {
        // Copy image back
        if (item.originalPath) {
          await execAsync(["wl-copy", "-t", "image/png", "<", item.originalPath]);
        } else {
          console.warn("[ClipboardCoordinator] Original image not available");
        }
      }
    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to copy item:", error);
      this.errorMessage = "Failed to copy item";
      this.notify("errorMessage");
    }
  }

  /**
   * Delete a clipboard item
   */
  async deleteItem(item: ClipboardItem): Promise<void> {
    try {
      // Remove from list
      this.items = this.items.filter((i) => i.id !== item.id);
      this.filterItems(this.searchText);
      this.notify("items");

      // Save to cache
      await this.cache.save(this.items);

      console.log(`[ClipboardCoordinator] Deleted item: ${item.id}`);
    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to delete item:", error);
    }
  }

 
  async clearAll(): Promise<void> {
    try {
      // Clear cliphist
      await execAsync(["cliphist", "wipe"]);

      // Clear our cache
      this.items = [];
      this.filteredItems = [];
      this.notify("items");
      this.notify("filteredItems");

      await this.cache.save([]);

      console.log("[ClipboardCoordinator] Cleared all clipboard history");
    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to clear history:", error);
    }
  }

  
  async refresh(): Promise<void> {
    this.isLoading = true;
    this.notify("isLoading");

    try {
      // Reload from cliphist
      await this.initialize();
    } finally {
      this.isLoading = false;
      this.notify("isLoading");
    }
  }


  dispose(): void {
    this.monitor.stop();
  }
}

// Singleton instance
let instance: ClipboardCoordinator | null = null;

export function getClipboardCoordinator(): ClipboardCoordinator {
  if (!instance) {
    instance = new ClipboardCoordinator();
  }
  return instance;
}