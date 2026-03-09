import Cairo from "gi://cairo";
import { Astal, Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { createComputed, onCleanup } from "ags";
import Pango from "gi://Pango";
import options from "../../services/settings";
import {
  osdHasProgress,
  osdIcon,
  osdLabel,
  osdShapeClass,
  osdValue,
  osdVisible,
  startOsdHooks,
  stopOsdHooks,
} from "../../services/osd";

export default function OnScreenDisplay() {
  const { TOP, BOTTOM } = Astal.WindowAnchor;

  const anchor = createComputed(() => {
    const barPosition = options["bar.position"]();
    return barPosition === "top" ? BOTTOM : TOP;
  });

  return (
    <window
      name="osd"
      namespace="osd"
      application={app}
      layer={Astal.Layer.OVERLAY}
      exclusivity={Astal.Exclusivity.IGNORE}
      keymode={Astal.Keymode.NONE}
      anchor={anchor}
      visible={osdVisible}
      cssClasses={["osd-window"]}
      marginTop={28}
      marginBottom={28}
      $={(self) => {
        const surface = self.get_native()?.get_surface();
        if (surface) {
          // Click-through while visible.
          surface.set_input_region(new Cairo.Region());
        }

        startOsdHooks();

        onCleanup(() => {
          stopOsdHooks();
          self.destroy();
        });
      }}
    >
      <revealer
        revealChild={osdVisible}
        transitionType={Gtk.RevealerTransitionType.CROSSFADE}
        transitionDuration={150}
      >
        <box
          cssClasses={osdShapeClass.as((shape) => ["lunar-osd", shape])}
          spacing={12}
        >
          <image iconName={osdIcon} pixelSize={22} cssClasses={["osd-icon"]} />
          <box orientation={Gtk.Orientation.VERTICAL} spacing={6} hexpand>
            <label
              label={osdLabel}
              cssClasses={["osd-label"]}
              maxWidthChars={28}
              ellipsize={Pango.EllipsizeMode.END}
              xalign={0}
            />
            <levelbar
              value={osdValue}
              visible={osdHasProgress}
              cssClasses={["osd-levelbar"]}
            />
          </box>
        </box>
      </revealer>
    </window>
  );
}
