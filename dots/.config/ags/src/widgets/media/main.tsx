import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { createBinding, createState, With, onCleanup } from "ags";
import Gio from "gi://Gio";
import Mpris from "gi://AstalMpris";
import { generateBackground, firstActivePlayer } from "../../utils/mpris";
import { Cover } from "./modules/Cover";
import { Info } from "./modules/Info";
import { CavaDraw } from "./modules/cava";
import options from "../../services/settings";

function MusicBox({ player }: { player: Mpris.Player }) {
  const [blurredCover, setBlurredCover] = createState(player.coverArt || "");
  let measureBox: Gtk.Widget | null = null;

  const coverBinding = createBinding(player, "coverArt");
  const unsubscribe = coverBinding.subscribe(() => {
    const coverArt = player.coverArt;
    if (coverArt) {
      generateBackground(coverArt).then(setBlurredCover);
    }
  });

  onCleanup(() => {
    unsubscribe();
  });

  // Initial blur
  if (player.coverArt) {
    generateBackground(player.coverArt).then(setBlurredCover);
  }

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
          file={blurredCover((path) => Gio.file_new_for_path(path))}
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
        <Cover player={player} />
        <Info player={player} />
      </box>
    </overlay>
  );
}

export default function MusicPlayer(gdkmonitor: Gdk.Monitor) {
  return (
    <window
      name="music-player"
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