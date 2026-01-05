import Mpris from "gi://AstalMpris";
import { createBinding } from "ags";
import { Gtk } from "ags/gtk4";
import { lengthStr } from "../../../../src/utils/mpris";

function PositionLabel({ player }: { player: Mpris.Player }) {
  return (
    <label
      cssClasses={["position-label"]}
      xalign={0}
      label={createBinding(player, "position")((pos) =>
        player.length > 0 ? lengthStr(pos) : ""
      )}
    />
  );
}

function LengthLabel({ player }: { player: Mpris.Player }) {
  return (
    <label
      cssClasses={["length-label"]}
      xalign={1}
      hexpand
      visible={createBinding(player, "length")((l) => l > 0)}
      label={createBinding(player, "length")(lengthStr)}
    />
  );
}

function ProgressSlider({ player }: { player: Mpris.Player }) {
  const length = createBinding(player, "length");

  return (
    <slider
      cssClasses={["progress-slider"]}
      hexpand
      visible={length((l) => l > 0)}
      value={createBinding(player, "position")}
      max={length}
      onChangeValue={({ value }) => {
        player.set_position?.(value) ?? (player.position = value);
      }}
    />
  );
}

export function TimeInfo({ player }: { player: Mpris.Player }) {
  return (
    <box orientation={Gtk.Orientation.VERTICAL} vexpand cssClasses={["time-info"]}>
      <box hexpand cssClasses={["time-labels"]}>
        <PositionLabel player={player} />
        <LengthLabel player={player} />
      </box>
      <ProgressSlider player={player} />
    </box>
  );
}
