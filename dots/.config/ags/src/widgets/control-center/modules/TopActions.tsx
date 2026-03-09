import { Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { execAsync } from "ags/process";
import { openCommandCenter } from "../../command-center/main";
import { rawOptions } from "../../../services/settings";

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
        onClicked={() => {
          app.get_window("system-menu")?.hide();
          openCommandCenter("settings");
        }}
      >
        <image iconName="settings-symbolic" />
      </button>

      <box hexpand />

      <button
        cssClasses={["qs-top-action-button", "power-action"]}
        tooltipText="Open power menu"
        onClicked={() => {
          app.get_window("system-menu")?.hide();
          openPowerMenu();
        }}
      >
        <image iconName="system-shutdown-symbolic" />
      </button>
    </box>
  );
}
