import { Gtk } from "ags/gtk4";
import { Icon } from "../../../global/components/Icon";
import { NavigationPillProps } from "../types";

/**
 * NavigationPill - Bottom navigation with active label
 */
export function NavigationPill({ 
  pages, 
  activePage, 
  onPageChange
}: NavigationPillProps) {
  
  return (
    <box 
      cssClasses={["navigation-pill"]} 
      spacing={8}
    >
      {pages.map((page) => {
        const isActive = activePage === page.id;
        
        return (
          <button
            cssClasses={[
              "nav-pill-button",
              isActive ? "active" : ""
            ]}
            onClicked={() => onPageChange(page.id)}
            tooltipText={page.label}
          >
            <box spacing={8}>
              <Icon 
                icon={page.icon} 
                size={20} 
                cssClasses={["nav-pill-icon"]} 
              />
              
              {/* Show label only for active page */}
              {isActive && (
                <label 
                  cssClasses={["nav-pill-label"]}
                  label={page.label}
                />
              )}
            </box>
          </button>
        );
      })}
    </box>
  );
}