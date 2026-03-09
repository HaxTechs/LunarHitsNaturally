import { Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { execAsync } from "ags/process";
import { openCommandCenter } from "../../command-center/main";
import { rawOptions } from "../../../services/settings";
import {
  actionHoverHint,
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";

const IDLE_HINT = "Quick Actions";

async function openPowerMenu() {
  const command = rawOptions["app.power-menu"]?.value || "wlogout";

  try {
    await execAsync(["bash", "-lc", command]);
  } catch (error) {
    console.error(`[QS] Failed to launch power menu command: ${command}`, error);
  }
}

export function TopActions() {
  return (
    <box
      cssClasses={["qs-top-actions"]}
      orientation={Gtk.Orientation.HORIZONTAL}
      spacing={8}
    >
      <button
        cssClasses={["qs-top-action-button", "settings-action"]}
        tooltipText="Open settings"
        valign={Gtk.Align.CENTER}
        onClicked={() => {
          app.get_window("system-menu")?.hide();
          openCommandCenter("settings");
        }}
      >
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint("Settings")}
          onLeave={() => clearActionHoverHint("Settings")}
        />
        <image iconName="settings-symbolic" />
      </button>

      <box
        cssClasses={["qs-top-actions-center"]}
        hexpand
        halign={Gtk.Align.CENTER}
        valign={Gtk.Align.CENTER}
      >
        <label
          cssClasses={actionHoverHint.as((hint) =>
            hint
              ? ["qs-top-actions-label", "active"]
              : ["qs-top-actions-label", "idle"],
          )}
          label={actionHoverHint.as((hint) => hint ?? IDLE_HINT)}
        />
      </box>

      <button
        cssClasses={["qs-top-action-button", "power-action"]}
        tooltipText="Open power menu"
        valign={Gtk.Align.CENTER}
        onClicked={() => {
          app.get_window("system-menu")?.hide();
          openPowerMenu();
        }}
      >
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint("Power Menu")}
          onLeave={() => clearActionHoverHint("Power Menu")}
        />
        <image iconName="system-shutdown-symbolic" />
      </button>
    </box>
  );
}
