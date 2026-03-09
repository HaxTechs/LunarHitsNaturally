import { Gtk } from "ags/gtk4";
import app from "ags/gtk4/app";
import { execAsync } from "ags/process";
import { createComputed, createState, onCleanup } from "ags";
import GLib from "gi://GLib";
import { openCommandCenter } from "../../command-center/main";
import { rawOptions } from "../../../services/settings";
import {
  actionHoverHint,
  clearActionHoverHint,
  setActionHoverHint,
} from "../../../services/ui/actionHint";

const IDLE_HINT = "Quick Actions";
const IDLE_HINT_DELAY_MS = 500;

async function openPowerMenu() {
  const command = rawOptions["app.power-menu"]?.value || "wlogout";

  try {
    await execAsync(["bash", "-lc", command]);
  } catch (error) {
    console.error(`[QS] Failed to launch power menu command: ${command}`, error);
  }
}

async function restartAgsShell() {
  try {
    await execAsync([
      "bash",
      "-lc",
      "(ags quit >/dev/null 2>&1 || pkill -x ags >/dev/null 2>&1); (ags run >/dev/null 2>&1 &)",
    ]);
  } catch (error) {
    console.error("[QS] Failed to restart AGS shell", error);
  }
}

export function TopActions() {
  const [showIdleHint, setShowIdleHint] = createState(true);
  let idleHintTimeoutId: number | null = null;

  const cancelIdleHintTimeout = () => {
    if (idleHintTimeoutId !== null) {
      GLib.source_remove(idleHintTimeoutId);
      idleHintTimeoutId = null;
    }
  };

  const centerLabel = createComputed(() => {
    const hint = actionHoverHint();

    if (hint) {
      return {
        text: hint,
        state: "active" as const,
      };
    }

    if (showIdleHint()) {
      return {
        text: IDLE_HINT,
        state: "idle" as const,
      };
    }

    return {
      text: "",
      state: "hidden" as const,
    };
  });

  return (
    <box
      cssClasses={["qs-top-actions"]}
      orientation={Gtk.Orientation.HORIZONTAL}
      spacing={8}
      $={() => {
        const syncIdleHintState = () => {
          const hint = actionHoverHint();
          cancelIdleHintTimeout();

          if (hint) {
            setShowIdleHint(false);
            return;
          }

          idleHintTimeoutId = GLib.timeout_add(
            GLib.PRIORITY_DEFAULT,
            IDLE_HINT_DELAY_MS,
            () => {
              setShowIdleHint(true);
              idleHintTimeoutId = null;
              return GLib.SOURCE_REMOVE;
            },
          );
        };

        const unsubscribe = actionHoverHint.subscribe(syncIdleHintState);
        syncIdleHintState();

        onCleanup(() => {
          unsubscribe();
          cancelIdleHintTimeout();
        });
      }}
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
          cssClasses={centerLabel.as((value) => [
            "qs-top-actions-label",
            value.state,
          ])}
          label={centerLabel.as((value) => value.text)}
        />
      </box>

      <button
        cssClasses={["qs-top-action-button", "restart-action"]}
        tooltipText="Restart AGS shell"
        valign={Gtk.Align.CENTER}
        onClicked={() => {
          app.get_window("system-menu")?.hide();
          clearActionHoverHint();
          restartAgsShell();
        }}
      >
        <Gtk.EventControllerMotion
          onEnter={() => setActionHoverHint("Restart Shell")}
          onLeave={() => clearActionHoverHint("Restart Shell")}
        />
        <image iconName="view-refresh-symbolic" />
      </button>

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
