import { Gtk } from "ags/gtk4";
import { With } from "ags";
import { Icon } from "../../../global/components/Icon";
import { NavigationPillProps } from "../types";

/**
 * NavigationPill - Bottom navigation with icon-based tabs
 */
export function NavigationPill({ 
  pages, 
  activePage, 
  onPageChange 
}: NavigationPillProps) {
  return (
    <box
      cssClasses={["navigation-pill"]}
      spacing={4}
      homogeneous={false}   
      halign={Gtk.Align.CENTER}
    >
      {/* Map through pages - each button watches state individually */}
      {pages.map((page) => (
        <With value={activePage}>
          {(activePageId) => {
            const isActive = activePageId === page.id;

            return (
              <button
                cssClasses={[
                  "nav-pill-button",
                  isActive ? "active" : "",
                  `nav-${page.id}` 
                ]}
                onClicked={() => {
                  onPageChange(page.id);
                }}
                tooltipText={page.label}
              >
                <box spacing={8} halign={Gtk.Align.CENTER}>
                  <Icon 
                    icon={page.icon} 
                    size={20} 
                    cssClasses={["nav-pill-icon"]} 
                  />
                  {/* Only show label when active */}
                  {isActive && (
                    <label 
                      cssClasses={["nav-pill-label"]} 
                      label={page.label} 
                    />
                  )}
                </box>
              </button>
            );
          }}
        </With>
      ))}
    </box>
  );
}