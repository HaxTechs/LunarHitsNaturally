import { With } from "ags";
import { Gdk, Gtk } from "ags/gtk4";
import Gio from "gi://Gio";
import { getCompositor, Client } from "../../../utils/compositor/hyprland";
import { getAppIcon } from "../../../utils/clients";

export function Clients({ gdkmonitor }: { gdkmonitor?: Gdk.Monitor } = {}) {
  const compositor = getCompositor();
  const monitorName = gdkmonitor?.get_connector() || null;

  const focusedClient = compositor.focusedClient((client: any) => {
    const c = client as Client | null;
    if (!c || (monitorName && c.monitor !== monitorName)) return null;
    return c;
  });

  const dispatch = (cmd: string, args: string) => {
    try {
      compositor.hyprland.dispatch(cmd, args);
    } catch (e) {
      console.error(`Hyprland dispatch failed: ${cmd}`, e);
    }
  };

  const getAddr = (c: Client) => `address:0x${c.address.replace("0x", "")}`;

  return (
    <box 
      cssClasses={["clients-container"]}
      visible={focusedClient((c) => !!c)}
    >
      <With value={focusedClient as any}>
        {(client: Client) => {
          if (!client) return <box visible={false} />;

          return (
            <button
              cssClasses={["client-info"]}
              $={(self) => {
                const menuModel = new Gio.Menu();
                const actions = new Gio.SimpleActionGroup();

                const addAction = (name: string, callback: () => void) => {
                  const action = new Gio.SimpleAction({ name });
                  action.connect("activate", callback);
                  actions.add_action(action);
                };

                // Workspaces
                const wsSection = new Gio.Menu();
                [1, 2, 3, 4, 5].forEach(i => {
                  wsSection.append(`Workspace ${i}`, `actions.move-${i}`);
                  addAction(`move-${i}`, () => dispatch("movetoworkspacesilent", `${i},${getAddr(client)}`));
                });
                menuModel.append_section("Move to Workspace", wsSection);

                // Actions
                menuModel.append("Toggle Floating", "actions.float");
                addAction("float", () => dispatch("togglefloating", getAddr(client)));

                menuModel.append("Close Window", "actions.close");
                addAction("close", () => dispatch("closewindow", getAddr(client)));

                menuModel.append("Force Kill", "actions.kill");
                addAction("kill", () => dispatch("killactive", ""));

                const popover = Gtk.PopoverMenu.new_from_model(menuModel);
                popover.set_parent(self);
                popover.set_has_arrow(true);

                self.insert_action_group("actions", actions);

                const gesture = Gtk.GestureClick.new();
                gesture.set_button(Gdk.BUTTON_SECONDARY);
                gesture.connect("released", () => popover.popup());
                self.add_controller(gesture);
                
                self.connect("unrealize", () => {
                  if (popover.get_parent() === self) {
                    popover.unparent();
                  }
                });
              }}
            >
              <box 
              spacing={8} 
              halign={Gtk.Align.START}
              >
                <image 
                iconName={getAppIcon(client.class, false)} 
                cssClasses={["client-icon"]} 
                />
                <box vexpand halign={Gtk.Align.START}>
                  <label 
                  label={client.class || "Unknown"} 
                  cssClasses={["client-class"]} 
                  ellipsize={3} 
                  />
                  <label 
                  label={client.title || "Unknown"} 
                  cssClasses={["client-title"]} 
                  ellipsize={3} maxWidthChars={35} 
                  />
                </box>
              </box>
            </button>
          );
        }}
      </With>
    </box>
  );
}