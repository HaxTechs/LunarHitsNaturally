import { Gtk, Gdk } from "ags/gtk4";
import { createBinding, createState, onCleanup, With } from "ags";
import Mpris from "gi://AstalMpris"; 
import { firstActivePlayer, hasActivePlayers, resolveCoverArt } from "../../../utils/mpris";
import { runMediaControl } from "../../../utils/mediaControls";
import { toggleMusicPlayerForMonitor } from "../../media/main";

function Cover({ player }: { player: Mpris.Player }) {
  const [coverPath, setCoverPath] = createState("");

  const refreshCover = () => {
    resolveCoverArt(player).then(setCoverPath);
  };

  const metadataBinding = createBinding(player, "metadata");
  const unsubscribe = metadataBinding.subscribe(refreshCover);

  onCleanup(() => {
    unsubscribe();
  });

  refreshCover();

  return (
    <box cssClasses={["media-cover-container"]}>
      <image
        cssClasses={["media-cover"]}
        overflow={Gtk.Overflow.HIDDEN}
        file={coverPath}
      />
    </box>
  );
}

function TrackInfo({ player }: { player: Mpris.Player }) {
  const trackText = createBinding(player, "metadata")(() => {
    if (!player.title) return "No Media";
    const artist = player.artist || "Unknown Artist";
    const title = player.title || "Unknown Track";
    return `${artist} - ${title}`;
  });

  return (
    <label
      cssClasses={["media-track-info"]}
      label={trackText}
      ellipsize={3} // End
      maxWidthChars={30}
    />
  );
}

function PlayPauseButton({ player }: { player: Mpris.Player }) {
  const iconName = createBinding(player, "playbackStatus")((status) => {
    return status === Mpris.PlaybackStatus.PLAYING
      ? "media-playback-pause-symbolic"
      : "media-playback-start-symbolic";
  });

  return (
    <button
      cssClasses={["media-control-btn"]}
      onClicked={() => runMediaControl("play-pause")}
      tooltipText={createBinding(player, "playbackStatus")((s) => 
        s === Mpris.PlaybackStatus.PLAYING ? "Pause" : "Play"
      )}
    >
      <image
        cssClasses={["media-play-icon"]}
        iconName={iconName}
      />
    </button>
  );
}

function MediaContent({
  player,
  gdkmonitor,
}: {
  player: Mpris.Player;
  gdkmonitor: Gdk.Monitor;
}) {
  return (
    <box cssClasses={["media-content-box"]} spacing={4}>
      <button
        cssClasses={["media-info-btn"]}
        onClicked={() => toggleMusicPlayerForMonitor(gdkmonitor)}
      >
        <box spacing={8}>
          <Cover player={player} />
          <TrackInfo player={player} />
        </box>
      </button>

        <PlayPauseButton player={player} />
    </box>
  );
}

export function Media({ gdkmonitor }: { gdkmonitor: Gdk.Monitor }) {
  return (
    <box
      cssClasses={["media-container"]}
      visible={hasActivePlayers}
    >
      <With value={firstActivePlayer}>
        {(player) => {
          if (!player) return <box />;
          return <MediaContent player={player} gdkmonitor={gdkmonitor} />;
        }}
      </With>
    </box>
  );
}
