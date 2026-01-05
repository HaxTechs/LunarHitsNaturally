import { Gtk } from "ags/gtk4";
import { createBinding, With } from "ags";
import { firstActivePlayer, hasActivePlayers } from "../../../utils/mpris";

function Cover({ player }: { player: any }) {
  return (
    <box cssClasses={["media-cover-container"]}>
      <image
        cssClasses={["media-cover"]}
        overflow={Gtk.Overflow.HIDDEN}
        file={createBinding(player, "coverArt")}
      />
    </box>
  );
}

function TrackInfo({ player }: { player: any }) {
  const trackText = createBinding(player, "metadata")(() => {
    if (!player.title) return "";
    const artist = player.artist || "Unknown Artist";
    const title = player.title || "Unknown Track";
    return `${artist} - ${title}`;
  });

  return (
    <label
      cssClasses={["media-track-info"]}
      label={trackText}
      ellipsize={3} 
      maxWidthChars={30}
    />
  );
}

function PlayPauseIcon({ player }: { player: any }) {
  const iconName = createBinding(player, "playbackStatus")((status) => {
    return status === 2 // Mpris.PlaybackStatus.PLAYING = 2
      ? "media-playback-pause-symbolic"
      : "media-playback-start-symbolic";
  });

  return (
    <image
      cssClasses={["media-play-icon"]}
      iconName={iconName}
    />
  );
}

function MediaBox({ player }: { player: any }) {
  return (
    <box cssClasses={["media-content"]} spacing={8}>
      <Cover player={player} />
      <TrackInfo player={player} />
      <PlayPauseIcon player={player} />
    </box>
  );
}

export function Media() {
  return (
    <box
      cssClasses={["media-container"]}
      visible={hasActivePlayers}
    >
      <With value={firstActivePlayer}>
        {(player) => {
          if (!player) return <box />;
          
          return (
            <button
              cssClasses={["media-button"]}
              onClicked={() => player.play_pause()}
            >
              <MediaBox player={player} />
            </button>
          );
        }}
      </With>
    </box>
  );
}