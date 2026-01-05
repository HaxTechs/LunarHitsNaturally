import Mpris from "gi://AstalMpris";
import GLib from "gi://GLib?version=2.0";
import { createBinding, createComputed } from "ags";
import { execAsync } from "ags/process";

const mpris = Mpris.get_default();
const MEDIA_CACHE_PATH = GLib.get_user_cache_dir() + "/ags/media";
const blurredPath = MEDIA_CACHE_PATH + "/blurred";

export function mprisStateIcon(status: Mpris.PlaybackStatus): string {
  return status === Mpris.PlaybackStatus.PLAYING
    ? "media-playback-pause-symbolic"
    : "media-playback-start-symbolic";
}

export async function generateBackground(
  coverpath: string | null,
): Promise<string> {
  if (!coverpath) return "";

  const relativePath = coverpath.substring(MEDIA_CACHE_PATH.length + 1);
  const blurred = GLib.build_filenamev([blurredPath, relativePath]);

  if (GLib.file_test(blurred, GLib.FileTest.EXISTS)) {
    return blurred;
  }

  const blurredDir = GLib.path_get_dirname(blurred);
  if (!GLib.file_test(blurredDir, GLib.FileTest.EXISTS)) {
    GLib.mkdir_with_parents(blurredDir, 0o755);
  }

  try {
    await execAsync(`magick "${coverpath}" -blur 0x22 "${blurred}"`);
    return blurred;
  } catch (e) {
    console.error("Background generation failed:", e);
    // Fallback to original
    return coverpath;
  }
}

export function lengthStr(length: number) {
  const min = Math.floor(length / 60).toString();
  const sec = Math.floor(length % 60)
    .toString()
    .padStart(2, "0");
  return min + ":" + sec;
}

export function filterActivePlayers(players: Mpris.Player[]) {
  return players.filter((player) => {
    const hasMetadata = !!player.title || !!player.artist;
    const isPlayingOrPaused = 
      player.playbackStatus === Mpris.PlaybackStatus.PLAYING || 
      player.playbackStatus === Mpris.PlaybackStatus.PAUSED;
    return hasMetadata && isPlayingOrPaused;
  });
}

const playersBinding = createBinding(mpris, "players");

export const activePlayers = createComputed(() => {
  const all = playersBinding() || [];
  return filterActivePlayers(all);
});

export const hasActivePlayers = createComputed(() => activePlayers().length > 0);

export const firstActivePlayer = createComputed(() => {
  const active = activePlayers();
  if (active.length === 0) return null;
  
  return active.find(p => p.playbackStatus === Mpris.PlaybackStatus.PLAYING) || active[0];
});

// Get MPRIS instance
export function getMpris() {
  return mpris;
}