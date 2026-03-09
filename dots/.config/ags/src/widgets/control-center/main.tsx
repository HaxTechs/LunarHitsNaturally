import { Astal, Gtk, Gdk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { Sliders } from "./modules/Sliders";
import { Toggles } from "./modules/Toggles";
import { NotificationSummaryList } from "./modules/NotificationSummaryList";
import { TopActions } from "./modules/TopActions";
import { clearActionHoverHint } from "../../services/ui/actionHint";

export default function SystemMenu() {
  const { TOP, RIGHT } = Astal.WindowAnchor;

  return (
    <window
      name="system-menu"
      namespace="system-menu"
      cssClasses={["system-menu-window"]}
      application={app}
      anchor={TOP | RIGHT}      
      keymode={Astal.Keymode.ON_DEMAND}
      exclusivity={Astal.Exclusivity.IGNORE}
      layer={Astal.Layer.OVERLAY}
      visible={false}
      $={(self) => {
        // ESC key to close
        const keyController = new Gtk.EventControllerKey();
        keyController.connect("key-pressed", (_, keyval) => {
          if (keyval === Gdk.KEY_Escape) {
            clearActionHoverHint();
            self.hide();
            return true;
          }
          return false;
        });
        self.add_controller(keyController);
      }}
    >
      <overlay>
        {/* BACKDROP */}
        <button
          cssClasses={["system-menu-backdrop"]}
          hexpand
          vexpand
          onClicked={() => {
            clearActionHoverHint();
            app.get_window("system-menu")?.hide();
          }}
        />

        {/* MENU CONTENT  */}
        <box
          $type="overlay"
          halign={Gtk.Align.END}
          valign={Gtk.Align.START}
          marginTop={44} 
          cssClasses={["system-menu"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={8}
          $={(self) => {
            const stopPropagation = new Gtk.GestureClick();
            stopPropagation.set_propagation_phase(Gtk.PropagationPhase.CAPTURE);
            stopPropagation.connect("pressed", () => {
              // Event consumed here, won't bubble to backdrop
            });
            self.add_controller(stopPropagation);
          }}
        >
          <TopActions />
          <Toggles />
          <Sliders />
          <NotificationSummaryList />
        </box>
      </overlay>
    </window>
  );
}

export function toggleSystemMenu() {
  const win = app.get_window("system-menu");
  if (win) {
    if (win.visible) {
      clearActionHoverHint();
      win.hide();
    } else {
      win.set_visible(true);
      win.present(); 
    }
  }
}
