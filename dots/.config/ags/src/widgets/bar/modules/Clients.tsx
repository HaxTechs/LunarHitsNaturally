import { With, createComputed, Accessor } from "ags";
import { Gdk, Gtk } from "ags/gtk4";
import { getCompositor, Client } from "../../../utils/compositor/hyprland";
import { getAppIcon } from "../../../utils/clients";

interface ClientsProps {
  gdkmonitor?: Gdk.Monitor;
}

export function Clients({ gdkmonitor }: ClientsProps = {}) {
  const compositor = getCompositor();
  const monitorName = gdkmonitor?.get_connector() || null;

const focusedClient = compositor.focusedClient((client) => {
  if (!client) return null;
  if (monitorName && client.monitor !== monitorName) return null;
  return client;
});

  return (
    <box 
    cssClasses={["clients-container"]}
    visible={focusedClient((client) => !!client)}
    >
        
      <With value={focusedClient}>
        {(client) => {
          if (!client) {
            return (
              <box cssClasses={["client-empty"]} visible={false}>
                <label label="No active window" />
              </box>
            );
          }

          const iconName = getAppIcon(client.class, false);
          const displayTitle = client.title || client.class || "Unknown";
          
          // Truncate long titles
          const maxLength = 40;
          const truncatedTitle = displayTitle.length > maxLength 
            ? displayTitle.substring(0, maxLength) + "..." 
            : displayTitle;

          return (
            <button
              cssClasses={["client-info"]}
              onClicked={() => {
                // Already focused, could add menu here later
                console.log("Active window clicked:", client.class);
              }}
              tooltipText={displayTitle}
            >
              <box spacing={8} halign={Gtk.Align.START}>
                <image 
                  iconName={iconName} 
                  cssClasses={["client-icon"]} 
                />
                <box  
                  cssClasses={["client-text"]}
                  halign={Gtk.Align.START}
                >
                  <label 
                    label={client.class || "Unknown"}
                    cssClasses={["client-class"]}
                    halign={Gtk.Align.START}
                    ellipsize={3} // ELLIPSIZE_END
                    maxWidthChars={25}
                  />
                  <label 
                    label={truncatedTitle}
                    cssClasses={["client-title"]}
                    halign={Gtk.Align.START}
                    ellipsize={3}
                    maxWidthChars={35}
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