import Mpris from "gi://AstalMpris";
import { createBinding } from "ags";
import { mprisStateIcon } from "../../../../src/utils/mpris";
import { runMediaControl } from "../../../utils/mediaControls";

export function Controls({
  player,
  widthRequest,
}: {
  player: Mpris.Player;
  widthRequest?: number;
}) {
  return (
    <centerbox
      cssClasses={["controls"]}
      vexpand={true}
      hexpand={false}
      widthRequest={widthRequest}
    >
      <button onClicked={() => runMediaControl("previous")} $type="start">
        <image iconName="media-skip-backward-symbolic" />
      </button>
      <button onClicked={() => runMediaControl("play-pause")} $type="center">
        <image
          iconName={createBinding(player, "playback_status")(mprisStateIcon)}
        />
      </button>
      <button onClicked={() => runMediaControl("next")} $type="end">
        <image iconName="media-skip-forward-symbolic" />
      </button>
    </centerbox>
  );
}
