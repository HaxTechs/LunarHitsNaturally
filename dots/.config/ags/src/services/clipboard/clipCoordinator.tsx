import { register, property } from "ags/gobject";
import { execAsync } from "ags/process";
import { ClipboardItem } from "./types";
import { ClipboardCache } from "./clipboardCache";
import { ClipboardMonitor } from "./clipboardMonitor";
import GObject from "gi://GObject";
import Gdk from "gi://Gdk";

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
  private isCopyingInternally: boolean = false;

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
        const content = line.substring(tabIndex + 1);
        const id = this.generateId(content);

        const normalizedContent = content
          .replace(/\n/g, " ")
          .replace(/\s+/g, " ")
          .trim();

        const preview = normalizedContent.length > 500
          ? normalizedContent.slice(0, 500) + "..."
          : normalizedContent;

        items.push({
          id,
          type: "text",
          content: normalizedContent,
          preview,
          timestamp: Date.now() - (items.length * 1000),
          cliphistId,
          description: this.getContentTypeDescription(normalizedContent),
          size: normalizedContent.length,
        });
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
    if (content.match(/^https?:\/\//)) return "URL";
    if (content.match(/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/)) return "Email";
    if (content.match(/^\d+$/)) return "Number";
    if (content.match(/^[\d\s\-\+\(\)/]+$/) && content.length > 3) return "Phone/ID";
    if (content.length >= 100) return "Long text";
    return `Text (${content.length} chars)`;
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
        const escapedContent = item.content.replace(/'/g, "'\"'\"'");
        await execAsync([
          "bash",
          "-c",
          `printf '%s' '${escapedContent}' | wl-copy`,
        ]);
        console.log("[ClipboardCoordinator] Copied text to clipboard");
      } else if (item.type === "image") {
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

      this.items = this.items.filter((i) => i.id !== item.id);
      
      if (this.searchText.trim()) {
        this.filterItems(this.searchText);
      } else {
        this.filteredItems = [...this.items];
      }

      await this.cache.save(this.items);

      console.log(`[ClipboardCoordinator]  Deleted. Items: ${this.items.length}`);
    } catch (error) {
      console.error("[ClipboardCoordinator] Failed to delete:", error);
    }
  }

  async clearAll(): Promise<void> {
    try {
      console.log("[ClipboardCoordinator] Clearing all...");

      await execAsync(["cliphist", "wipe"]);

      this.items = [];
      this.filteredItems = [];

      await this.cache.save([]);

      console.log("[ClipboardCoordinator] Cleared all");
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