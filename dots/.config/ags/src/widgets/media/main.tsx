import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createBinding, createState, For, With, onCleanup } from "ags";
import Gio from "gi://Gio";
import Mpris from "gi://AstalMpris";
import { generateBackground, firstActivePlayer, resolveCoverArt } from "../../utils/mpris";
import { Cover } from "./modules/Cover";
import { Info } from "./modules/Info";
import { CavaDraw } from "./modules/cava";
import options from "../../services/settings";

export function getMusicPlayerWindowName(gdkmonitor: Gdk.Monitor): string {
  const connector = gdkmonitor.get_connector();
  const monitorId = connector
    ? connector
    : (() => {
        const geometry = gdkmonitor.get_geometry();
        return `${geometry.x}-${geometry.y}-${geometry.width}x${geometry.height}`;
      })();

  return `music-player-${monitorId}`;
}

function hideAllMusicWindows() {
  const monitors = app.get_monitors();

  for (const monitor of monitors) {
    const name = getMusicPlayerWindowName(monitor);
    const win = app.get_window(name);
    if (win) {
      win.hide();
    }
  }
}

export function toggleMusicPlayerForMonitor(gdkmonitor: Gdk.Monitor) {
  const windowName = getMusicPlayerWindowName(gdkmonitor);
  const win = app.get_window(windowName);

  if (!win) {
    return;
  }

  const targetWasVisible = win.get_visible();
  hideAllMusicWindows();

  if (!targetWasVisible) {
    win.set_visible(true);
    win.present();
  }
}

function MusicBox({ player }: { player: Mpris.Player }) {
  const [coverPath, setCoverPath] = createState("");
  const [blurredCover, setBlurredCover] = createState("");
  let measureBox: Gtk.Widget | null = null;

  const refreshCover = async () => {
    const path = await resolveCoverArt(player);
    setCoverPath(path);
    if (path) {
      setBlurredCover(await generateBackground(path));
    } else {
      setBlurredCover("");
    }
  };

  const metadataBinding = createBinding(player, "metadata");
  const unsubscribe = metadataBinding.subscribe(refreshCover);

  onCleanup(() => {
    unsubscribe();
  });

  refreshCover();

  return (
    <overlay
      $={(self) => {
        if (measureBox) {
          self.set_measure_overlay(measureBox, true);
        }
      }}
    >
      {/* Blurred background layer */}
      <Gtk.ScrolledWindow $type="overlay">
        <Gtk.Picture
          cssClasses={["blurred-cover"]}
          file={blurredCover((path) => (path ? Gio.file_new_for_path(path) : null))}
          contentFit={Gtk.ContentFit.COVER}
        />
      </Gtk.ScrolledWindow>

      {/* Content layer */}
     <box
        cssClasses={["cava-container"]}
        $type="overlay"
        visible={options["media.cava.enabled"]} 
        canTarget={false}
      >
        <CavaDraw
          hexpand
          vexpand
          style={options["media.cava.style"]} 
        />
      </box>
        <box
        $type="overlay"
        $={(self) => {
          measureBox = self;
        }}
      >
        <Cover coverPath={coverPath} />
        <Info player={player} />
      </box>
    </overlay>
  );
}

function MusicPlayerWindow({ gdkmonitor }: { gdkmonitor: Gdk.Monitor }) {
  return (
    <window
      name={getMusicPlayerWindowName(gdkmonitor)}
      namespace="music-player"
      cssClasses={["music", "window"]}
      application={app}
      gdkmonitor={gdkmonitor}
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.IGNORE}
      anchor={ 
        Astal.WindowAnchor.TOP 
      }
      keymode={Astal.Keymode.ON_DEMAND}
      visible={false}
      marginTop={55}
    >
      <box>
        <With value={firstActivePlayer}>
          {(player) =>
            player ? (
              <MusicBox player={player} />
            ) : (
              <box cssClasses={["no-media"]}>
                <label label="No media playing" />
              </box>
            )
          }
        </With>
      </box>
    </window>
  );
}

export default function MusicPlayer() {
  const monitors = createBinding(app, "monitors");

  return (
    <For each={monitors} cleanup={(win) => (win as Gtk.Window).destroy()}>
      {(monitor) => <MusicPlayerWindow gdkmonitor={monitor} />}
    </For>
  );
}
