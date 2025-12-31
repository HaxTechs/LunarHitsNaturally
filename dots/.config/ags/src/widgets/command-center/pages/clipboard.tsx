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
const emailIcon = `${ICON_PATH}/emails.svg`;
const phoneIcon = `${ICON_PATH}/phone.svg`;

type TabType = "all" | "images" | "url" | "code" | "email" | "phone";

const TABS: { id: TabType, label: string, icon: string }[] = [
    { id: "all", label: "All", icon: ALL_ICON },
    // { id: "images", label: "Images", icon: IMAGE_ICON },
    // { id: "url", label: "Links", icon: linkIcon },
    // { id: "code", label: "Code", icon: codeIcon },
    // { id: "email", label: "Emails", icon: emailIcon },
    // { id: "phone", label: "Phones", icon: phoneIcon },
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
      <ClipboardContent activeTab={activeTab.peek()} coordinator={coordinator} />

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
      vexpand hexpand
      vscrollbarPolicy={Gtk.PolicyType.AUTOMATIC}
      hscrollbarPolicy={Gtk.PolicyType.NEVER}
      onEdgeReached={(_, pos) => {
        if (pos === Gtk.PositionType.BOTTOM) setRenderLimit(prev => prev + 50);
      }}
    >
      <With value={createBinding(coordinator, "filteredItems")}>
        {(items: ClipboardItem[]) => {
          const tabItems = items.filter(item => {
            if (activeTab === "all") return true;
            if (activeTab === "images") return item.type === "image";
            // This matches tabs like "url", "code", "email", "phone"
            return item.description === activeTab;
          });

          const displayItems = tabItems.slice(0, renderLimit.peek());

          if (displayItems.length === 0) {
            return (
              <box cssClasses={["clipboard-empty"]} orientation={Gtk.Orientation.VERTICAL} vexpand halign={Gtk.Align.CENTER} valign={Gtk.Align.CENTER} spacing={16}>
                <Icon icon={EMPTY_ICON} size={64} />
                <label cssClasses={["empty-text"]} label={`No ${activeTab} items found`} />
              </box>
            );
          }

          return (
            <box cssClasses={["clipboard-grid-container"]} orientation={Gtk.Orientation.VERTICAL} spacing={8}>
              {displayItems.map((item) => (
                <ClipboardItemCard key={item.id} item={item} coordinator={coordinator} />
              ))}

              {tabItems.length > renderLimit.peek() && (
                <button cssClasses={["load-more-btn"]} onClicked={() => setRenderLimit(prev => prev + 100)}>
                  <label label={`Load more (${tabItems.length - renderLimit.peek()} remaining)...`} />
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
  const [thumbPath, setThumbPath] = createState(""); 
  const badge = item.type === "text" ? getContentTypeBadge(item.description) : null;

  if (item.type === "image" && thumbPath.peek() === "") {
    coordinator.getThumbnail(item.cliphistId).then((path: string) => {
      if (path) setThumbPath(path);
    });
  }

  return (
    <box  
      cssClasses={["clipboard-item-card"]}
      $={(self) => {
        const hover = new Gtk.EventControllerMotion();
        hover.connect("enter", () => setIsHovered(true));
        hover.connect("leave", () => setIsHovered(false));
        self.add_controller(hover);

        const click = new Gtk.GestureClick();
        click.connect("released", () => {
          coordinator.copyItem(item);
          self.add_css_class("copied-flash");
          setTimeout(() => self.remove_css_class("copied-flash"), 500);
        });
        self.add_controller(click);
      }}
    >
      <box cssClasses={["clipboard-item-content"]} spacing={12} hexpand>
        
        <box cssClasses={["clipboard-item-visual"]}>
          {item.type === "image" && thumbPath.as(p => p !== "") ? (
            <box 
              cssClasses={["clipboard-image-preview"]}
              css={thumbPath.as(p => `background-image: url('${p}');`)}
            />
          ) : (
            <Icon icon={getClipboardTypeIcon(item.type)} size={24} />
          )}
        </box>

        {/* Center: Preview and Meta */}
        <box orientation={Gtk.Orientation.VERTICAL} spacing={4} hexpand>
          {badge && (
            <box cssClasses={["content-badge", badge.cssClass]} halign={Gtk.Align.START}>
              <label label={badge.label} cssClasses={["badge-label"]} />
            </box>
          )}

          <label
            cssClasses={["clipboard-item-preview", item.description === "code" ? "code-font" : ""]}
            label={item.type === "image" ? "Image Data" : item.preview.replace(/\n/g, " ↵ ")}
            ellipsize={Pango.EllipsizeMode.END}
            maxWidthChars={60}
            halign={Gtk.Align.START}
            lines={item.type === "image" ? 1 : 2}
            wrap={false} 
          />

          <box cssClasses={["clipboard-item-meta"]} spacing={8}>
             <label label={item.type === "text" ? `${item.size} chars` : "Binary"} />
             <label label="•" />
             <label label={formatTimestamp(item.timestamp)} />
          </box>
        </box>

         <box opacity={isHovered.as(h => h ? 1 : 0)} valign={Gtk.Align.CENTER}>
          <button
            cssClasses={["clipboard-delete-button"]}
            onClicked={() => coordinator.deleteItem(item)}
          >
            <label label="✕" />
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