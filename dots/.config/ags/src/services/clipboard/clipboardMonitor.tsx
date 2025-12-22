import { subprocess, execAsync, Process } from "ags/process";
import GLib from "gi://GLib";
import Gio from "gi://Gio";
import Gdk from "gi://Gdk?version=4.0";
import { ClipboardItem } from "./types";

export class ClipboardMonitor {
  private watcher: Process | null = null;
  private onNewItem: ((item: ClipboardItem) => void) | null = null;

  constructor(callback: (item: ClipboardItem) => void) {
    this.onNewItem = callback;
  }

  /**
   * Start monitoring clipboard with cliphist
   */
  async start(): Promise<boolean> {
    try {
      const cliphist = GLib.find_program_in_path("cliphist");
      const wlPaste = GLib.find_program_in_path("wl-paste");

      if (!cliphist || !wlPaste) {
        console.error("[ClipboardMonitor] cliphist or wl-paste not found");
        return false;
      }

      if (await this.isWatcherRunning()) {
        console.log("[ClipboardMonitor] Watcher already running");
        return true;
      }

      this.watcher = subprocess(
        ["wl-paste", "--watch", "cliphist", "store"],
        (stdout) => {
          this.onClipboardChange();
        },
        (stderr) => {
          if (stderr.trim()) {
            console.warn("[ClipboardMonitor] stderr:", stderr);
          }
        }
      );

      console.log("[ClipboardMonitor] Started watching clipboard");
      return true;
    } catch (error) {
      console.error("[ClipboardMonitor] Failed to start:", error);
      return false;
    }
  }

  /**
   * Check if watcher process is already running
   */
  private async isWatcherRunning(): Promise<boolean> {
    try {
      const output = await execAsync(["pgrep", "-f", "wl-paste.*cliphist"]);
      return output.trim().length > 0;
    } catch {
      return false;
    }
  }

  /**
   * Called when clipboard changes - fetch latest item from cliphist
   */
  private async onClipboardChange(): Promise<void> {
    try {
      // Get latest clipboard item from cliphist
      const output = await execAsync(["cliphist", "list"]);
      const lines = output.split("\n").filter(Boolean);

      if (lines.length === 0) {
        return;
      }

      // Parse the first line (most recent)
      const latestLine = lines[0];
      const item = await this.parseCliphistLine(latestLine);

      if (item && this.onNewItem) {
        this.onNewItem(item);
      }
    } catch (error) {
      console.error("[ClipboardMonitor] Failed to fetch latest item:", error);
    }
  }

  /**
   * Parse a cliphist line into ClipboardItem
   * Format: "<id>\t<content>"
   */
  private async parseCliphistLine(line: string): Promise<ClipboardItem | null> {
    try {
      const tabIndex = line.indexOf("\t");
      if (tabIndex === -1) {
        return null;
      }

      const cliphistId = line.substring(0, tabIndex);
      const content = line.substring(tabIndex + 1);

      // Generate unique ID based on content + timestamp
      const id = this.generateId(content);

      // Detect if it's an image
      const isImage = await this.isImageContent(content);

      if (isImage) {
        return {
          id,
          type: "image",
          content: content, // Image file path or data
          preview: "", // Will be set when thumbnail is generated
          timestamp: Date.now(),
          cliphistId,
          description: "Image",
        };
      } else {
        // Text content
        const normalizedContent = content
          .replace(/\n/g, " ")
          .replace(/\s+/g, " ")
          .trim();

        const preview = normalizedContent.length > 500
          ? normalizedContent.slice(0, 500) + "..."
          : normalizedContent;

        return {
          id,
          type: "text",
          content: normalizedContent,
          preview,
          timestamp: Date.now(),
          cliphistId,
          description: this.getContentTypeDescription(normalizedContent),
          size: normalizedContent.length,
        };
      }
    } catch (error) {
      console.error("[ClipboardMonitor] Failed to parse line:", error);
      return null;
    }
  }

  /**
   * Check if clipboard content is an image
   */
  private async isImageContent(content: string): Promise<boolean> {
    try {
      // Check if it's a file path to an image
      if (content.match(/\.(png|jpg|jpeg|webp|gif|bmp)$/i)) {
        const file = Gio.File.new_for_path(content);
        return file.query_exists(null);
      }

      // Check if clipboard has image mime type
      const display = Gdk.Display.get_default();
      if (!display) return false;

      const clipboard = display.get_clipboard();
      const formats = clipboard.get_formats();
      
      // Check for image mime types
      const mimeTypes = formats.get_mime_types() || [];
      return mimeTypes.some((mime: string) => mime.startsWith("image/"));
    } catch (error) {
      return false;
    }
  }

  /**
   * Generate ID from content hash
   */
  private generateId(content: string): string {
    let hash = 0;
    for (let i = 0; i < content.length; i++) {
      const char = content.charCodeAt(i);
      hash = (hash << 5) - hash + char;
      hash = hash & hash;
    }
    return `clip_${Math.abs(hash).toString(36)}_${Date.now()}`;
  }

  /**
   * Get content type description (from matshell)
   */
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
   * Stop monitoring
   */
  stop(): void {
    if (this.watcher) {
      try {
        this.watcher.kill();
        console.log("[ClipboardMonitor] Stopped watching clipboard");
      } catch (error) {
        console.error("[ClipboardMonitor] Failed to stop watcher:", error);
      }
    }
  }
}