import { subprocess, execAsync, Process } from "ags/process";
import GLib from "gi://GLib";
import Gio from "gi://Gio";
import Gdk from "gi://Gdk?version=4.0";
import { ClipboardItem } from "./types";

export class ClipboardMonitor {
  private watcher: Process | null = null;
  private onNewItem: ((item: ClipboardItem) => void) | null = null;
  private pollInterval: number | null = null;
  private lastClipboardContent: string = "";
  private cliphistDbPath: string;


  constructor(callback: (item: ClipboardItem) => void) {
    this.onNewItem = callback;
    
    const cacheDir = GLib.get_user_cache_dir();
    this.cliphistDbPath = `${cacheDir}/cliphist/db`;
  }

  
  async start(): Promise<boolean> {
    try {
      const cliphist = GLib.find_program_in_path("cliphist");
      const wlPaste = GLib.find_program_in_path("wl-paste");

      if (!cliphist || !wlPaste) {
        console.error("[ClipboardMonitor] cliphist or wl-paste not found");
        return false;
      }

      // Ensure wl-paste --watch is running in background
      if (!(await this.isWatcherRunning())) {
        console.log("[ClipboardMonitor] Starting wl-paste watcher...");
        this.watcher = subprocess(
          ["wl-paste", "--watch", "cliphist", "store"],
          () => {}, 
          (stderr) => {
            if (stderr.trim()) {
              console.warn("[ClipboardMonitor] watcher stderr:", stderr);
            }
          }
        );
      }

      this.startPolling();

      this.startFileWatcher();

      console.log("[ClipboardMonitor] Started monitoring clipboard");
      return true;
    } catch (error) {
      console.error("[ClipboardMonitor] Failed to start:", error);
      return false;
    }
  }

  private startPolling(): void {
    this.pollInterval = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 500, () => {
      this.checkForChanges();
      return true; 
    });

    console.log("[ClipboardMonitor] Started polling");
  }

  private startFileWatcher(): void {
    try {
      const file = Gio.File.new_for_path(this.cliphistDbPath);
      
      if (!file.query_exists(null)) {
        console.warn("[ClipboardMonitor] Cliphist db not found, using polling only");
        return;
      }

      const monitor = file.monitor_file(Gio.FileMonitorFlags.NONE, null);
      
      monitor.connect("changed", () => {
        console.log("[ClipboardMonitor] Cliphist db changed");
        this.checkForChanges();
      });

      console.log("[ClipboardMonitor] Started file watcher");
    } catch (error) {
      console.warn("[ClipboardMonitor] File watcher failed, using polling only:", error);
    }
  }


  private async checkForChanges(): Promise<void> {
    try {
      const output = await execAsync(["cliphist", "list"]);
      const lines = output.split("\n").filter(Boolean);

      if (lines.length === 0) {
        return;
      }


      const latestLine = lines[0];
      
    
      const tabIndex = latestLine.indexOf("\t");
      if (tabIndex === -1) return;
      
      const content = latestLine.substring(tabIndex + 1);

      if (content === this.lastClipboardContent) {
        return;
      }

      this.lastClipboardContent = content;

      const item = await this.parseCliphistLine(latestLine);

      if (item && this.onNewItem) {
        console.log("[ClipboardMonitor] New clipboard item detected");
        this.onNewItem(item);
      }
    } catch (error) {
    }
  }

  private async isWatcherRunning(): Promise<boolean> {
    try {
      const output = await execAsync(["pgrep", "-f", "wl-paste.*cliphist"]);
      return output.trim().length > 0;
    } catch {
      return false;
    }
  }

  private async parseCliphistLine(line: string): Promise<ClipboardItem | null> {
    try {
      const tabIndex = line.indexOf("\t");
      if (tabIndex === -1) {
        return null;
      }

      const cliphistId = line.substring(0, tabIndex);
      const content = line.substring(tabIndex + 1);

      const id = this.generateId(content);

      const isImage = await this.isImageContent(content);

      if (isImage) {
        return {
          id,
          type: "image",
          content: content,
          preview: "",
          timestamp: Date.now(),
          cliphistId,
          description: "Image",
        };
      } else {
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
      
      const mimeTypes = formats.get_mime_types() || [];
      return mimeTypes.some((mime: string) => mime.startsWith("image/"));
    } catch (error) {
      return false;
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


  stop(): void {
    // Stop polling
    if (this.pollInterval !== null) {
      GLib.source_remove(this.pollInterval);
      this.pollInterval = null;
      console.log("[ClipboardMonitor] Stopped polling");
    }

    if (this.watcher) {
      try {
        this.watcher.kill();
        console.log("[ClipboardMonitor] Stopped watcher process");
      } catch (error) {
        console.error("[ClipboardMonitor] Failed to stop watcher:", error);
      }
    }
  }
}