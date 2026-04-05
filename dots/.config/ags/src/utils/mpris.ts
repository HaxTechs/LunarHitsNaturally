import Mpris from "gi://AstalMpris";
import GLib from "gi://GLib?version=2.0";
import { createExternal } from "ags";
import { execAsync } from "ags/process";

const mpris = Mpris.get_default();
const MEDIA_CACHE_PATH = GLib.get_user_cache_dir() + "/ags/media";
const coverPath = MEDIA_CACHE_PATH + "/covers";
const blurredPath = MEDIA_CACHE_PATH + "/blurred";
const inflightCovers = new Map<string, Promise<string>>();

function ensureDir(path: string) {
  if (!GLib.file_test(path, GLib.FileTest.EXISTS)) {
    GLib.mkdir_with_parents(path, 0o755);
  }
}

function hashedPath(baseDir: string, seed: string, extension: string) {
  ensureDir(baseDir);
  const hash = GLib.compute_checksum_for_string(GLib.ChecksumType.SHA1, seed, -1);
  return `${baseDir}/${hash}.${extension}`;
}

function fileExtension(path: string, fallback: string) {
  const match = path.match(/\.([A-Za-z0-9]+)(?:$|[?#])/);
  return match ? match[1].toLowerCase() : fallback;
}

function uriToPath(uri: string) {
  const [path] = GLib.filename_from_uri(uri);
  return path ?? "";
}

export async function resolveCoverArt(player: Mpris.Player): Promise<string> {
  const localCover = player.coverArt?.trim() ?? "";
  if (localCover && GLib.file_test(localCover, GLib.FileTest.EXISTS)) {
    return localCover;
  }

  const artUrl = player.artUrl?.trim() ?? "";
  if (!artUrl) {
    return "";
  }

  if (artUrl.startsWith("file://")) {
    const path = uriToPath(artUrl);
    return path && GLib.file_test(path, GLib.FileTest.EXISTS) ? path : "";
  }

  if (!/^https?:\/\//i.test(artUrl)) {
    return GLib.file_test(artUrl, GLib.FileTest.EXISTS) ? artUrl : "";
  }

  const cached = hashedPath(coverPath, artUrl, fileExtension(artUrl, "jpg"));
  if (GLib.file_test(cached, GLib.FileTest.EXISTS)) {
    return cached;
  }

  const inFlight = inflightCovers.get(artUrl);
  if (inFlight) {
    return inFlight;
  }

  const download = execAsync([
    "curl",
    "-L",
    "--fail",
    "--silent",
    "--show-error",
    "-o",
    cached,
    artUrl,
  ])
    .then(() => cached)
    .catch((error) => {
      console.warn("Cover art download failed:", error);
      return "";
    })
    .finally(() => {
      inflightCovers.delete(artUrl);
    });

  inflightCovers.set(artUrl, download);
  return download;
}

export function findPlayer(players: Mpris.Player[]): Mpris.Player | undefined {
  // get the first active player
  const activePlayer = players.find(
    (p) => p.playback_status === Mpris.PlaybackStatus.PLAYING,
  );
  if (activePlayer) return activePlayer;

  // otherwise get the first "working" player
  return players.find((p) => p.title !== undefined);
}

export function mprisStateIcon(status: Mpris.PlaybackStatus): string {
  return status === Mpris.PlaybackStatus.PLAYING
    ? "media-playback-pause-symbolic"
    : "media-playback-start-symbolic";
}

export async function generateBackground(
  coverpath: string | null,
): Promise<string> {
  if (!coverpath) return "";

  const blurred = hashedPath(blurredPath, coverpath, fileExtension(coverpath, "png"));

  if (GLib.file_test(blurred, GLib.FileTest.EXISTS)) {
    return blurred;
  }

  try {
    await execAsync(["magick", coverpath, "-blur", "0x22", blurred]);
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
  return players.filter((player: Mpris.Player) => {
    if (!player.title && !player.artist) {
      return false;
    }

    // Only include players that are playing or paused
    if (player.playback_status) {
      return [
        Mpris.PlaybackStatus.PLAYING,
        Mpris.PlaybackStatus.PAUSED,
      ].includes(player.playback_status);
    }

    return true;
  });
}

export const activePlayers = createExternal(mpris.get_players(), (set) => {
  const interval = setInterval(() => {
    set(mpris.get_players());
  }, 1000);

  return () => {
    clearInterval(interval);
  };
});

export const hasActivePlayers = activePlayers(
  (players) => filterActivePlayers(players).length > 0,
);

export const firstActivePlayer = activePlayers((players) => {
  const active = filterActivePlayers(players);
  return active.length > 0 ? active[0] : null;
});
