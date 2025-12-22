import { Gtk } from "ags/gtk4";
import { createBinding, createState, With } from "ags";
import { getClipboardCoordinator } from "../../../services/clipboard";
import { ClipboardItem } from "../../../services/clipboard/types";
import { Icon } from "../../../global/components/Icon";

// Icon paths
const ICON_PATH = "src/global/assets/svg/navigation";
const COPY_ICON = `${ICON_PATH}/copy.svg`;
const DELETE_ICON = `${ICON_PATH}/close.svg`;
const EMPTY_ICON = `${ICON_PATH}/empty.svg`;
const All_ICON = `${ICON_PATH}/all.svg`;
const IMAGE_ICON = `${ICON_PATH}/images.svg`;

type TabType = "all" | "images";


export function ClipboardPage() {
  const coordinator = getClipboardCoordinator();
  const [activeTab, setActiveTab] = createState<TabType>("all");

  return (
    <box
      cssClasses={["clipboard-page", "page"]}
      orientation={Gtk.Orientation.VERTICAL}
      vexpand
      hexpand
    >

      <box cssClasses={["clipboard-tabs"]} spacing={8} halign={Gtk.Align.CENTER}>
        <button
          cssClasses={activeTab.as(tab => 
            tab === "all" ? ["tab-button", "active"] : ["tab-button"]
          )}
          onClicked={() => setActiveTab("all")}
        >
          <box spacing={8}>
           <Icon icon={All_ICON} size={23} cssClasses={["empty-icon"]}/>
          <label label="All" />
          </box>
         
        </button>

        <button
          cssClasses={activeTab.as(tab => 
            tab === "images" ? ["tab-button", "active"] : ["tab-button"]
          )}
          onClicked={() => setActiveTab("images")}
        >
        <box spacing={8}>
           <Icon icon={IMAGE_ICON} size={23} cssClasses={["empty-icon"]}/>
          <label label="Images" />
          </box>        
          </button>
      </box>

      {/* Content area */}
      <ClipboardContent activeTab={activeTab.get()} coordinator={coordinator} />

      {/* Clear all button */}
      <box cssClasses={["clipboard-actions"]} halign={Gtk.Align.CENTER}>
        <button
          cssClasses={["clear-all-button"]}
          onClicked={() => coordinator.clearAll()}
        >
          <label label="Clear All History" />
        </button>
      </box>
    </box>
  );
}


interface ClipboardContentProps {
  activeTab: TabType;
  coordinator: any;
}

function ClipboardContent({ activeTab, coordinator }: ClipboardContentProps) {
  return (
    <scrolledwindow
      cssClasses={["clipboard-scroll"]}
      vexpand
      hexpand
      vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
      hscrollbarPolicy={Gtk.PolicyType.NEVER}
    >
      <With value={createBinding(coordinator, "filteredItems")}>
        {(items: ClipboardItem[]) => {
          // Filter by tab type
          const displayItems = activeTab === "images"
            ? items.filter(item => item.type === "image")
            : items;

          if (displayItems.length === 0) {
            return (
              <box
                cssClasses={["clipboard-empty"]}
                orientation={Gtk.Orientation.VERTICAL}
                spacing={16}
                vexpand
                halign={Gtk.Align.CENTER}
                valign={Gtk.Align.CENTER}
              >
                  <Icon icon={EMPTY_ICON} size={64} cssClasses={["empty-icon"]}/>
                
                <label
                  cssClasses={["empty-text"]}
                  label={activeTab === "images" ? "No images in clipboard" : "Clipboard is empty"}
                />
                <label
                  cssClasses={["empty-hint"]}
                  label="Copy something to see it here"
                />
              </box>
            );
          }

          return (
            <box
              cssClasses={["clipboard-grid-container"]}
              orientation={Gtk.Orientation.VERTICAL}
              spacing={12}
            >
              {displayItems.map((item) => (
                <ClipboardItemCard
                  // key={item.id}
                  item={item}
                  coordinator={coordinator}
                />
              ))}
            </box>
          );
        }}
      </With>
    </scrolledwindow>
  );
}

interface ClipboardItemCardProps {
  item: ClipboardItem;
  coordinator: any;
}

function ClipboardItemCard({ item, coordinator }: ClipboardItemCardProps) {
  const [isHovered, setIsHovered] = createState(false);

  return (
    <box  
      cssClasses={["clipboard-item-card"]}
      $={(self) => {
        const hoverController = new Gtk.EventControllerMotion();
        hoverController.connect("enter", () => setIsHovered(true));
        hoverController.connect("leave", () => setIsHovered(false));
        self.add_controller(hoverController);

        const clickController = new Gtk.GestureClick();
        clickController.connect("released", () => {
          coordinator.copyItem(item);
        });
        self.add_controller(clickController);
      }}
    >
      <box cssClasses={["clipboard-item-content"]} spacing={12}>
        {/* Icon or thumbnail */}
        <box cssClasses={["clipboard-item-icon"]}>
          <label
            cssClasses={["clipboard-type-icon"]}
            label={item.type === "image" ? "🖼️" : "📝"}
          />
        </box>

        {/* Content preview */}
        <box
          cssClasses={["clipboard-item-text"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={4}
          hexpand
        >
          <label
            cssClasses={["clipboard-item-preview"]}
            label={item.preview || item.content}
            ellipsize={3}
            maxWidthChars={60}
            halign={Gtk.Align.START}
            wrap
          />

          <box cssClasses={["clipboard-item-meta"]} spacing={8}>
            <label
              cssClasses={["clipboard-item-type"]}
              label={item.description || item.type}
            />
            <label cssClasses={["meta-separator"]} label="•" />
            <label
              cssClasses={["clipboard-item-time"]}
              label={formatTimestamp(item.timestamp)}
            />
          </box>
        </box>

        {/* Delete button - now properly stops propagation */}
        <box visible={isHovered}>
          <button
            cssClasses={["clipboard-delete-button"]}
            onClicked={(event) => {
              // event.stopPropagation();  
              coordinator.deleteItem(item);
            }}
          >
            <label label="✕" cssClasses={["delete-icon"]} />
          </button>
        </box>
      </box>
    </box>
  );
}

/**
 * Format timestamp as relative time
 */
function formatTimestamp(timestamp: number): string {
  const now = Date.now();
  const diff = now - timestamp;

  const seconds = Math.floor(diff / 1000);
  const minutes = Math.floor(seconds / 60);
  const hours = Math.floor(minutes / 60);
  const days = Math.floor(hours / 24);

  if (seconds < 60) {
    return "Just now";
  } else if (minutes < 60) {
    return `${minutes}m ago`;
  } else if (hours < 24) {
    return `${hours}h ago`;
  } else if (days < 7) {
    return `${days}d ago`;
  } else {
    const date = new Date(timestamp);
    return date.toLocaleDateString();
  }
}