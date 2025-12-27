import { Gtk } from "ags/gtk4";
import { createBinding, createState, With } from "ags";
import { getClipboardCoordinator } from "../../../services/clipboard";
import { ClipboardItem } from "../../../services/clipboard/types";
import { Icon } from "../../../global/components/Icon";
import Pango from "gi://Pango";

function getClipboardTypeIcon(type: ClipboardItem["type"]) {
  switch (type) {
    case "image":
      return IMAGE_ICON;
    case "text":
    default:
      return textIcon;
  }
}


// Icon paths
const ICON_PATH = "src/global/assets/svg/navigation";
const EMPTY_ICON = `${ICON_PATH}/empty.svg`;
const ALL_ICON = `${ICON_PATH}/all.svg`;
const IMAGE_ICON = `${ICON_PATH}/images.svg`;
const textIcon = `${ICON_PATH}/text.svg`;
const codeIcon = `${ICON_PATH}/code.svg`;
const linkIcon = `${ICON_PATH}/link.svg`;
const emailIcon = `${ICON_PATH}/email.svg`;
const phoneIcon = `${ICON_PATH}/phone.svg`;

type TabType = "all" | "images" | "url" | "code" | "email" | "phone";

const TABS: { id: TabType, label: string, icon: string }[] = [
    { id: "all", label: "All", icon: ALL_ICON },
    { id: "images", label: "Images", icon: IMAGE_ICON },
    { id: "url", label: "Links", icon: linkIcon },
    { id: "code", label: "Code", icon: codeIcon },
    { id: "email", label: "Emails", icon: emailIcon },
    { id: "phone", label: "Phones", icon: phoneIcon },
];

/**
 * Get icon and badge styling based on content type
 */
function getContentTypeBadge(description: string | undefined): { label: string; cssClass: string } {
  switch (description) {
    case "url":
      return {label: "URL", cssClass: "badge-url" };
    case "email":
      return { label: "Email", cssClass: "badge-email" };
    case "phone":
      return { label: "Phone", cssClass: "badge-phone" };
    case "number":
      return { label: "Number", cssClass: "badge-number" };
    case "code":
      return { label: "Code", cssClass: "badge-code" };
    case "long-text":
      return { label: "Long text", cssClass: "badge-long" };
    case "multi-line":
      return { label: "Multi-line", cssClass: "badge-multiline" };
    default:
      return { label: "Text", cssClass: "badge-text" };
  }
}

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
      {/* Tabs */}
      <box cssClasses={["clipboard-tabs"]} spacing={8}
      halign={Gtk.Align.CENTER}
      >
        {TABS.map(tab => (
            <button
                cssClasses={activeTab.as(curr => curr === tab.id ? ["tab-button", "active"] : ["tab-button"])}
                onClicked={() => setActiveTab(tab.id)}
            >
                <box spacing={4}>
                    <Icon icon={tab.icon} />
                    <label label={tab.label} />
                </box>
            </button>
        ))}
    </box>
      {/* <box cssClasses={["clipboard-tabs"]} spacing={8} halign={Gtk.Align.CENTER}>
        <button
          cssClasses={activeTab.as(tab => 
            tab === "all" ? ["tab-button", "active"] : ["tab-button"]
          )}
          onClicked={() => setActiveTab("all")}
        >
          <box spacing={8}>
            <Icon icon={ALL_ICON} size={20} cssClasses={["tab-icon"]}/>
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
            <Icon icon={IMAGE_ICON} size={20} cssClasses={["tab-icon"]}/>
            <label label="Images" />
          </box>        
        </button>
      </box> */}

      {/* Content area */}
      <ClipboardContent activeTab={activeTab.get()} coordinator={coordinator} />

      {/* Clear all button */}
      <box cssClasses={["clipboard-actions"]} halign={Gtk.Align.CENTER}>
        <button
          cssClasses={["clear-all-button"]}
          onClicked={() => coordinator.clearAll()}
        >
          <label label="🗑️ Clear All History" />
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
    const [renderLimit, setRenderLimit] = createState(50);

  return (
    
    <scrolledwindow
      cssClasses={["clipboard-scroll"]}
      vexpand
      hexpand
      vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
      hscrollbarPolicy={Gtk.PolicyType.NEVER}

      onEdgeReached={(self, pos) => {
        if (pos === Gtk.PositionType.BOTTOM) {
          setRenderLimit(prev => prev + 50);
        }
      }}
    >
      <With value={createBinding(coordinator, "filteredItems")}>
        {(items: ClipboardItem[]) => {
        // 3. Filter items based on tab
          const tabItems = activeTab === "images"
            ? items.filter(item => item.type === "image")
            : items;

          const displayItems = tabItems.slice(0, renderLimit.get());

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
              spacing={8}
            >
              {displayItems.map((item) => (
                
                <ClipboardItemCard key={item.id} item={item} coordinator={coordinator} />
               ))}

               {tabItems.length > renderLimit.get() && (
                <button 
                   cssClasses={["load-more-btn"]} 
                   onClicked={() => setRenderLimit(prev => prev + 100)}
                >
                  <label label={`Load more (${tabItems.length - renderLimit.get()} remaining)...`} />
                </button>
              )}
            </box>
          );
        }}
      </With>
    </scrolledwindow>
  );
}

interface ClipboardItemCardProps {
  key: string;
  item: ClipboardItem;
  coordinator: any;
}

function ClipboardItemCard({ item, coordinator }: ClipboardItemCardProps) {
  const [isHovered, setIsHovered] = createState(false);
  const badge = item.type === "text" ? getContentTypeBadge(item.description) : null;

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
          console.log(`📋 Copying item (${item.content.length} chars)`);
          coordinator.copyItem(item);
          self.add_css_class("copied-flash");
          setTimeout(() => self.remove_css_class("copied-flash"), 500);
        });
        self.add_controller(clickController);
      }}
    >
      <box cssClasses={["clipboard-item-content"]} spacing={12}>
        {/* Type indicator */}
        <box cssClasses={["clipboard-item-icon"]}>
          <Icon
            icon={getClipboardTypeIcon(item.type)}
            size={20}
            cssClasses={["clipboard-type-icon"]}
          />
        </box>


        {/* Content preview */}
        <box
          cssClasses={["clipboard-item-text"]}
          orientation={Gtk.Orientation.VERTICAL}
          spacing={6}
          hexpand
        >
          {/* Smart badge */}
          {badge && (
            <box cssClasses={["content-badges"]} spacing={4}>
              <box cssClasses={["content-badge", badge.cssClass]}>
                <label label={badge.label} cssClasses={["badge-label"]} />
              </box>
            </box>
          )}

          {/* Preview text */}
          <label
            cssClasses={["clipboard-item-preview", item.description === "code" ? "code-font" : ""]}
            label={item.preview.replace(/\n/g, " ↵ ")}
            ellipsize={Pango.EllipsizeMode.END}
            maxWidthChars={80}
            halign={Gtk.Align.START}
            lines={2}
            wrap={false} 
          />

          {/* Meta info */}
          <box cssClasses={["clipboard-item-meta"]} spacing={8}>
            <label
              cssClasses={["clipboard-item-size"]}
              label={item.type === "text" ? `${item.content.length} chars` : "Image"}
            />
            <label cssClasses={["meta-separator"]} label="•" />
            <label
              cssClasses={["clipboard-item-time"]}
              label={formatTimestamp(item.timestamp)}
            />
          </box>
        </box>

        {/* Delete button */}
        <box 
            opacity={isHovered.as(h => h ? 1 : 0)}  
            cssClasses={["clipboard-actions-box"]}
            valign={Gtk.Align.CENTER} 
            vexpand={false}           
        >
          <button
            cssClasses={["clipboard-delete-button"]}
            onClicked={() => {
              console.log(`🗑️ Deleting item: ${item.id}`);
              coordinator.deleteItem(item);
            }}
            tooltipText="Delete"
            valign={Gtk.Align.CENTER} 
            vexpand={false}           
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