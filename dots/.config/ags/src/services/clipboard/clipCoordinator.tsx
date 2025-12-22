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

/**
 * Initialize clipboard service
 */
private async initialize(): Promise<void> {
  try {
    let cachedItems = await this.cache.load();

    if (cachedItems.length === 0) {
      console.log("[ClipboardCoordinator] Cache empty, loading from cliphist...");
      cachedItems = await this.loadFromCliphist();
    }

    this.items = await this.cache.cleanup(cachedItems);

    this.items.sort((a, b) => b.timestamp - a.timestamp);

    // Limit to max items
    if (this.items.length > this.maxItems) {
      this.items = this.items.slice(0, this.maxItems);
    }

    this.filteredItems = this.items;
    this.notify("items");
    this.notify("filteredItems");

    console.log(`✅ Loaded ${this.items.length} clipboard items`);

    await this.monitor.start();

    // Save to cache
    if (this.items.length > 0) {
      await this.cache.save(this.items);
    }
  } catch (error) {
    console.error("[ClipboardCoordinator] Initialization failed:", error);
    this.errorMessage = "Failed to initialize clipboard";
    this.notify("errorMessage");
  }
}

/**
 * Load clipboard items from cliphist
 */
private async loadFromCliphist(): Promise<ClipboardItem[]> {
  try {
    const output = await execAsync(["cliphist", "list"]);
    const lines = output.split("\n").filter(Boolean);

    const items: ClipboardItem[] = [];

    for (const line of lines) {
      const tabIndex = line.indexOf("\t");
      if (tabIndex === -1) continue;

      const cliphistId = line.substring(0, tabIndex);
      const content = line.substring(tabIndex + 1);

      const id = this.generateId(content);

      const normalizedContent = content
        .replace(/\n/g, " ")
        .replace(/\s+/g, " ")
        .trim();

      const preview = normalizedContent.length > 500
        ? normalizedContent.slice(0, 500) + "..."
        : normalizedContent;

      const item: ClipboardItem = {
        id,
        type: "text", 
        content: normalizedContent,
        preview,
        timestamp: Date.now() - (items.length * 1000), 
        cliphistId,
        description: this.getContentTypeDescription(normalizedContent),
        size: normalizedContent.length,
      };

      items.push(item);
    }

    console.log(`[ClipboardCoordinator] Loaded ${items.length} items from cliphist`);
    return items;
  } catch (error) {
    console.error("[ClipboardCoordinator] Failed to load from cliphist:", error);
    return [];
  }
}


private generateId(content: string): string {
  let hash = 0;
  for (let i = 0; i < content.length; i++) {
    const char = content.charCodeAt(i);
    hash = (hash << 5) - hash + char;
    hash = hash & hash;
  }
  return `clip_${Math.abs(hash).toString(36)}_${Date.now()}`;
}


private getContentTypeDescription(content: string): string {
  if (content.match(/^https?:\/\//)) {
    return "URL";
  }
  if (content.match(/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/)) {
    return "Email";
  }
  if (content.match(/^\d+$/)) {
    return "Number";
  }
  if (content.match(/^[\d\s\-\+\(\)/]+$/) && content.length > 3) {
    return "Phone/ID";
  }
  if (content.length >= 100) {
    return "Long text";
  }
  return `Text (${content.length} chars)`;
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
    if (item.type === "text" && item.cliphistId) {
      // Use cliphist decode for better formatting
      const cliphistLine = `${item.cliphistId}\t${item.content}`;
      const escapedContent = cliphistLine.replace(/'/g, "'\"'\"'");
      
      await execAsync([
        "bash",
        "-c",
        `printf '%s' '${escapedContent}' | cliphist decode | wl-copy`,
      ]);
      console.log("[ClipboardCoordinator] Copied text to clipboard");
    } else if (item.type === "image") {
      // ... image handling
    }
  } catch (error) {
    console.error("[ClipboardCoordinator] Failed to copy item:", error);
  }
}

  /**
   * Delete a clipboard item
   */
async deleteItem(item: ClipboardItem): Promise<void> {
  try {
    console.log(`[ClipboardCoordinator] Deleting item: ${item.id}`);

    // Delete from cliphist using the original line content
    if (item.cliphistId) {
      // Reconstruct the cliphist format: "<id>\t<content>"
      const cliphistLine = `${item.cliphistId}\t${item.content}`;
      const escapedContent = cliphistLine.replace(/'/g, "'\"'\"'");
      
      await execAsync([
        "bash",
        "-c",
        `printf '%s' '${escapedContent}' | cliphist delete`,
      ]);
      
      console.log(`[ClipboardCoordinator] Deleted from cliphist: ${item.cliphistId}`);
    }

    // Remove from our list
    this.items = this.items.filter((i) => i.id !== item.id);
    
    // Update filtered items
    this.filterItems(this.searchText);
    
    // Notify observers
    this.notify("items");
    this.notify("filteredItems");

    // Save updated cache
    await this.cache.save(this.items);

    console.log(`[ClipboardCoordinator] Item deleted successfully`);
  } catch (error) {
    console.error("[ClipboardCoordinator] Failed to delete item:", error);
    this.errorMessage = "Failed to delete item";
    this.notify("errorMessage");
  }
}



async clearAll(): Promise<void> {
  try {
    console.log("[ClipboardCoordinator] Clearing all clipboard history...");

    // Clear cliphist
    await execAsync(["cliphist", "wipe"]);

    // Clear our cache
    this.items = [];
    this.filteredItems = [];
    
    this.notify("items");
    this.notify("filteredItems");

    await this.cache.save([]);

    console.log("[ClipboardCoordinator] ✅ Cleared all clipboard history");
  } catch (error) {
    console.error("[ClipboardCoordinator] Failed to clear history:", error);
    this.errorMessage = "Failed to clear history";
    this.notify("errorMessage");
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
const instance = new ClipboardCoordinator();

export function getClipboardCoordinator(): ClipboardCoordinator {
  return instance;
}