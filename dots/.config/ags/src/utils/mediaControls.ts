import GLib from "gi://GLib";
import { execAsync } from "ags/process";

const mediaControlScript = `${GLib.get_home_dir()}/.config/hypr/hyprland/scripts/media-control.sh`;

export async function runMediaControl(action: "play-pause" | "play" | "pause" | "next" | "previous") {
  try {
    await execAsync([mediaControlScript, action]);
  } catch (error) {
    console.error(`Media control failed for ${action}:`, error);
  }
}
