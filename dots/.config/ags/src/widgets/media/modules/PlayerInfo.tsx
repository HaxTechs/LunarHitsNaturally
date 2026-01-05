import { Gtk } from "ags/gtk4";
import Mpris from "gi://AstalMpris";
import { createBinding } from "ags";

export function PlayerInfo({ player }: { player: Mpris.Player }) {
  const iconName = createBinding(player, "entry")((entry) => {
    if (entry === "spotify") return "spotify-client";
    // Add more icon mappings as needed
    return entry || "multimedia-player-symbolic";
  });

  return (
    <box cssClasses={["player-info"]} halign={Gtk.Align.END}>
      <image
        cssClasses={["player-icon"]}
        halign={Gtk.Align.END}
        tooltipText={createBinding(player, "identity")}
        iconName={iconName}
      />
    </box>
  );
}

