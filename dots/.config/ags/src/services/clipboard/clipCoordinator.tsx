import { register, property } from "ags/gobject";
import { execAsync } from "ags/process";
import { ClipboardItem } from "./types";
import GObject from "gi://GObject";
import GLib from "gi://GLib";

/**
 * ClipboardCoordinator 
 */
@register()
export class ClipboardCoordinator extends GObject.Object {
  @property(Array) items: ClipboardItem[] = [];
  @property(Array) filteredItems: ClipboardItem[] = [];
  @property(String) searchText: string = "";
  @property(Boolean) isLoading: boolean = false;
  @property(String) errorMessage: string = "";

  private pollInterval: number | null = null;
  private lastItemCount: number = 0;

  constructor() {
    super();
    console.log("📋 ClipboardCoordinator initialized (simple mode)");
    this.initialize();
  }

  private async initialize(): Promise<void> {
    // Load initial items
    await this.refresh();
    
    // Start polling cliphist for changes every 1 second
    this.startPolling();
  }

  /**
   * Poll cliphist for changes
   * Simple and effective - no complex file watching needed
   */
  private startPolling(): void {
    this.pollInterval = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 1000, () => {
      this.checkForUpdates();
      return true; // Continue polling
    });
    
    console.log("📋 Started polling cliphist");
  }

  /**
   * Check if cliphist has new items
   */
  private async checkForUpdates(): Promise<void> {
    try {
      const output = await execAsync(["cliphist", "list"]);
      const lines = output.split("\n").filter(Boolean);
      
      // Only refresh if count changed
      if (lines.length !== this.lastItemCount) {
        console.log(`📋 Clipboard updated: ${this.lastItemCount} → ${lines.length} items`);
        await this.refresh();
      }
    } catch (error) {
      // Ignore errors during polling
    }
  }

  /**
   * Load items from cliphist
   * Simple: just parse the list for display
   */
  async refresh(): Promise<void> {
    this.isLoading = true;
    
    try {
      const output = await execAsync(["cliphist", "list"]);
      const lines = output.split("\n").filter(Boolean);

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
          content: line, // Store full line for cliphist operations
          preview: preview.substring(0, 100), // Truncate for UI
          timestamp: Date.now() - (index * 1000), // Approximate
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
      this.filteredItems = [];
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

  /**
   * Copy item to clipboard
   * THE RIGHT WAY: Use cliphist decode to get FULL original content!
   */
  async copyItem(item: ClipboardItem): Promise<void> {
    try {
      console.log(`📋 Copying item #${item.cliphistId}`);

      if (item.type === "image") {
        // For images, decode and copy
        await execAsync([
          "bash", "-c",
          `echo "${item.cliphistId}" | cliphist decode | wl-copy`
        ]);
        console.log("✅ Image copied");
      } else {
        // For text, decode preserves ALL formatting!
        await execAsync([
          "bash", "-c",
          `echo "${item.cliphistId}" | cliphist decode | wl-copy`
        ]);
        console.log("✅ Text copied (with original formatting)");
      }
    } catch (error) {
      console.error("❌ Failed to copy:", error);
      this.errorMessage = "Failed to copy item";
    }
  }

  /**
   * Delete item from history
   */
  async deleteItem(item: ClipboardItem): Promise<void> {
    try {
      console.log(`🗑️ Deleting item #${item.cliphistId}`);

      // Use the full line for deletion
      const escapedContent = item.content.replace(/'/g, "'\"'\"'");
      await execAsync([
        "bash", "-c",
        `printf '%s' '${escapedContent}' | cliphist delete`
      ]);

      // Remove from local list
      this.items = this.items.filter((i) => i.id !== item.id);
      this.filteredItems = this.filteredItems.filter((i) => i.id !== item.id);
      this.lastItemCount = this.items.length;

      console.log("✅ Deleted");
    } catch (error) {
      console.error("❌ Failed to delete:", error);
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