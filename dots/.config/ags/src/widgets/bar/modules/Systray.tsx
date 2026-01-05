import Tray from "gi://AstalTray";
import { For, createBinding, createState, createComputed } from "ags";
import { Gtk } from "ags/gtk4";

const tray = Tray.get_default();

export const hasTrayItems = createBinding(tray, "items")((items) => items.length > 0);

function SysTrayItem({ item }: { item: any }) {
  return (
    <menubutton
      cssClasses={["tray-item"]}
      tooltipMarkup={createBinding(item, "tooltipMarkup")}
      $={(self) => {
        self.menuModel = item.menuModel;
        self.insert_action_group("dbusmenu", item.actionGroup);
        item.connect("notify::action-group", () => {
          self.insert_action_group("dbusmenu", item.actionGroup);
        });
      }}
    >
      <image gicon={createBinding(item, "gicon")} />
    </menubutton>
  );
}

export function SysTray() {
  const [expanded, setExpanded] = createState(false);
  const MAX_VISIBLE = 3; 

  const allItems = createBinding(tray, "items");
  
  const visibleItems = createComputed(() => {
    const items = allItems();
    return expanded() ? items : items.slice(0, MAX_VISIBLE);
  });
  const isVisible = createComputed(() => allItems().length > 0);

  const hasOverflow = createComputed(() => allItems().length > MAX_VISIBLE);
  
  const hiddenCount = createComputed(() => Math.max(0, allItems().length - MAX_VISIBLE));

  return (
    <box 
      cssClasses={["systray-container"]}
      visible={isVisible}
      spacing={4}
    >
      {/* Visible tray items */}
      <box cssClasses={["systray-visible"]} spacing={4}>
        <For each={visibleItems}>
          {(item) => <SysTrayItem item={item} />}
        </For>
      </box>

      {/* Expand/Collapse button  */}
      <revealer
        revealChild={hasOverflow}
        transitionType={Gtk.RevealerTransitionType.SLIDE_LEFT}
        transitionDuration={200}
      >
        <button
          cssClasses={["systray-toggle"]}
          onClicked={() => setExpanded((v) => !v)}
          tooltipText={expanded((e) => e ? "Show less" : "Show more")}
        >
          <box spacing={4}>
            <label
              label={hiddenCount((count) => `+${count}`)}
              cssClasses={["systray-count"]}
              visible={expanded((e) => !e)}
            />
            <label
              label={expanded((e) => e ? "" : "")}
              cssClasses={["systray-arrow", "material-icon"]}
            />
          </box>
        </button>
      </revealer>
    </box>
  );
}