import { register, property } from "ags/gobject";
import { execAsync } from "ags/process";
import { ClipboardItem } from "./types";
import { ClipboardCache } from "./clipboardCache";
import { ClipboardMonitor } from "./clipboardMonitor";
import GObject from "gi://GObject";
import Gio from "gi://Gio";

@register()
export class ClipboardCoordinator extends GObject.Object {
  @property(Array) items: ClipboardItem[] = [];
  @property(Array) filteredItems: ClipboardItem[] = [];
  @property(String) searchText: string = "";
  @property(Boolean) isLoading: boolean = false;
  @property(Number) selectedIndex: number = 0;
  @property(String) errorMessage: string = "";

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

  private async initialize(): Promise<void> {
    try {
      let cachedItems = await this.cache.load();

      if (cachedItems.length === 0) {
        console.log("[ClipboardCoordinator] Cache empty, loading from cliphist...");
        cachedItems = await this.loadFromCliphist();
      }

      cachedItems = await this.cache.cleanup(cachedItems);
      cachedItems.sort((a, b) => b.timestamp - a.timestamp);

      if (cachedItems.length > this.maxItems) {
        cachedItems = cachedItems.slice(0, this.maxItems);
      }

      this.items = cachedItems;
      this.filteredItems = cachedItems;

      console.log(`Loaded ${this.items.length} clipboard items`);

      await this.monitor.start();

      if (this.items.length > 0) {
        await this.cache.save(this.items);
      }
    } catch (error) {
      console.error("[ClipboardCoordinator] Initialization failed:", error);
      this.errorMessage = "Failed to initialize clipboard";
    }
  }

  private async loadFromCliphist(): Promise<ClipboardItem[]> {
    try {
      const output = await execAsync(["cliphist", "list"]);
      const lines = output.split("\n").filter(Boolean);

      const items: ClipboardItem[] = [];

      for (const line of lines) {
        const tabIndex = line.indexOf("\t");
        if (tabIndex === -1) continue;

        const cliphistId = line.substring(0, tabIndex);
        const rawContent = line.substring(tabIndex + 1); // KEEP RAW!
        const id = this.generateId(rawContent);

        // Check if it's an image (cliphist stores base64 for images)
        const isImage = this.detectImageContent(rawContent);

        if (isImage) {
          // Handle image
          const imagePath = await this.saveImageFromCliphist(rawContent, id);
          items.push({
            id,
            type: "image",
            content: rawContent, // Keep base64/path
            preview: "Image",
            timestamp: Date.now() - (items.length * 1000),
            cliphistId,
            description: "Image",
            originalPath: imagePath,
            thumbnailPath: imagePath, // Could generate thumbnail here
          });
        } else {
          // Handle text - CRITICAL FIX: Keep original content!
          const normalizedForSearch = rawContent
            .replace(/\n/g, " ")
            .replace(/\s+/g, " ")
            .trim();

          const preview = normalizedForSearch.length > 100
            ? normalizedForSearch.slice(0, 100) + "..."
            : normalizedForSearch;

          items.push({
            id,
            type: "text",
            content: rawContent, 
            preview, 
            timestamp: Date.now() - (items.length * 1000),
            cliphistId,
            description: this.getContentTypeDescription(rawContent),
            size: rawContent.length,
          });
        }
      }

      console.log(`[ClipboardCoordinator] Loaded ${items.length} items from cliphist`);
      return items;
    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to load from cliphist:", error);
      return [];
    }
  }


  private detectImageContent(content: string): boolean {
    // Cliphist stores images with special markers
    return content.includes("[[img]]") || 
           content.startsWith("data:image/") ||
           content.match(/\.(png|jpg|jpeg|gif|webp)$/i) !== null;
  }


  private async saveImageFromCliphist(content: string, itemId: string): Promise<string> {
    try {
      const imagePath = this.cache.getOriginalPath(itemId);
      
      if (content.match(/\.(png|jpg|jpeg|gif|webp)$/i)) {
        return content;
      }

      const imageData = content.replace("[[img]]", "").trim();
      
      // Save to file
      const file = Gio.File.new_for_path(imagePath);

      return imagePath;
    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to save image:", error);
      return "";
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
    // URL 
    if (content.match(/^https?:\/\/[^\s]+$/i)) {
      return "url";
    }
    
    // Email
    if (content.match(/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/)) {
      return "email";
    }
    
    // Phone number 
    if (content.match(/^[\+]?[(]?[0-9]{3}[)]?[-\s\.]?[0-9]{3}[-\s\.]?[0-9]{4,6}$/)) {
      return "phone";
    }
    
    // Pure number
    if (content.match(/^\d+$/)) {
      return "number";
    }
    
    // Code 
    if (content.match(/[{}();]/) && content.split("\n").length > 3) {
      return "code";
    }
    
    // Long text
    if (content.length > 200) {
      return "long-text";
    }
    
    // Multi-line
    if (content.split("\n").length > 3) {
      return "multi-line";
    }
    
    // Default
    return "text";
  }

  private async onNewClipboardItem(item: ClipboardItem): Promise<void> {
    try {
      const exists = this.items.some((existing) => existing.content === item.content);

      if (exists) {
        console.log("[ClipboardCoordinator] Item already exists, skipping");
        return;
      }

      this.items = [item, ...this.items];

      if (this.items.length > this.maxItems) {
        this.items = this.items.slice(0, this.maxItems);
      }

      if (this.searchText.trim()) {
        this.filterItems(this.searchText);
      } else {
        this.filteredItems = [...this.items];
      }

      await this.cache.save(this.items);

      console.log(`[ClipboardCoordinator] New item added: ${item.type} (${item.description})`);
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
    this.filterItems(query);
  }

  private filterItems(query: string): void {
    if (!query.trim()) {
      this.filteredItems = [...this.items];
    } else {
      const lowerQuery = query.toLowerCase();
      this.filteredItems = this.items.filter((item) =>
        item.content.toLowerCase().includes(lowerQuery) ||
        item.description?.toLowerCase().includes(lowerQuery)
      );
    }

    this.selectedIndex = 0;
  }

 
  async copyItem(item: ClipboardItem): Promise<void> {
  try {
    if (item.type === "text") {
      
      const tempFile = `/tmp/lunar-clipboard-${Date.now()}`;
      const file = Gio.File.new_for_path(tempFile);
      
      file.replace_contents(
        item.content, 
        null,
        false,
        Gio.FileCreateFlags.REPLACE_DESTINATION,
        null
      );
      
      // Copy
      await execAsync(["bash", "-c", `wl-copy < '${tempFile}'`]);
      
      // Cleanup
      file.delete(null);
      
      console.log(`[ClipboardCoordinator] Copied ${item.content.length} chars`);
    } else if (item.type === "image") {
      if (item.originalPath) {
        await execAsync(["bash", "-c", `wl-copy -t image/png < '${item.originalPath}'`]);
        console.log("[ClipboardCoordinator] Copied image");
      } else {
        console.warn("[ClipboardCoordinator] No image path available");
      }
    }
  } catch (error) {
    console.error("[ClipboardCoordinator] Failed to copy:", error);
    this.errorMessage = "Failed to copy item";
    this.notify("errorMessage");
  }
}
 
async deleteItem(item: ClipboardItem): Promise<void> {
    try {
      console.log(`[ClipboardCoordinator] Deleting item: ${item.id}`);

      if (item.cliphistId) {
        const cliphistLine = `${item.cliphistId}\t${item.content}`;
        const escapedContent = cliphistLine.replace(/'/g, "'\"'\"'");

        await execAsync([
          "bash",
          "-c",
          `printf '%s' '${escapedContent}' | cliphist delete`,
        ]);

        console.log(`[ClipboardCoordinator] Deleted from cliphist: ${item.cliphistId}`);
      }

      // Delete associated files for images
      if (item.type === "image") {
        if (item.thumbnailPath) {
          try {
            const file = Gio.File.new_for_path(item.thumbnailPath);
            if (file.query_exists(null)) {
              file.delete(null);
            }
          } catch {}
        }
        if (item.originalPath) {
          try {
            const file = Gio.File.new_for_path(item.originalPath);
            if (file.query_exists(null)) {
              file.delete(null);
            }
          } catch {}
        }
      }

      this.items = this.items.filter((i) => i.id !== item.id);
      
      if (this.searchText.trim()) {
        this.filterItems(this.searchText);
      } else {
        this.filteredItems = [...this.items];
      }

      await this.cache.save(this.items);

    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to delete:", error);
    }
  }

  async clearAll(): Promise<void> {
    try {
      console.log("[ClipboardCoordinator] Clearing all...");

      await execAsync(["cliphist", "wipe"]);

      // Delete all image files
      for (const item of this.items) {
        if (item.type === "image") {
          if (item.thumbnailPath) {
            try {
              Gio.File.new_for_path(item.thumbnailPath).delete(null);
            } catch {}
          }
          if (item.originalPath) {
            try {
              Gio.File.new_for_path(item.originalPath).delete(null);
            } catch {}
          }
        }
      }

      this.items = [];
      this.filteredItems = [];

      await this.cache.save([]);

    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to clear:", error);
    }
  }

  async refresh(): Promise<void> {
    this.isLoading = true;
    try {
      await this.initialize();
    } finally {
      this.isLoading = false;
    }
  }

  dispose(): void {
    this.monitor.stop();
  }
}

// Singleton
const instance = new ClipboardCoordinator();

export function getClipboardCoordinator(): ClipboardCoordinator {
  return instance;
}