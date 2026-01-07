import app from "ags/gtk4/app";
import { Astal, Gtk, Gdk } from "ags/gtk4";
import { With } from "ags";
import Mpris from "gi://AstalMpris";
import Gio from "gi://Gio?version=2.0";
import { firstActivePlayer } from "../../utils/mpris";
import { Cover } from "./modules/Cover";
import { Info } from "./modules/Info";

function MusicBox({ player }: { player: Mpris.Player }) {
  let measureBox: Gtk.Widget | null = null;

  return (
    <overlay
      cssClasses={["music-popup"]}
      $={(self) => {
        if (measureBox) {
          self.set_measure_overlay(measureBox, true);
        }
      }}
    >
      <box
        $={(self) => (measureBox = self)}
        cssClasses={["music-popup-measure"]}
      />

      {/* Background */}
      <Gtk.Picture
        cssClasses={["music-popup-bg"]}
        file={player.cover_art ? Gio.file_new_for_path(player.cover_art) : undefined}
        contentFit={Gtk.ContentFit.COVER}
      />

      {/* Foreground content */}
      <box cssClasses={["music-popup-content"]}>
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
      application={app}
      gdkmonitor={gdkmonitor}
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.NORMAL}
      anchor={Astal.WindowAnchor.TOP}
      visible={false}
      marginTop={50}
    >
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
    </window>
  );
}