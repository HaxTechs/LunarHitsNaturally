import { Gtk } from "ags/gtk4";
import { With } from "ags";
import { Page, PageId } from "../types";

interface ContentViewProps {
  pages: Page[];
  activePage: any; 
}

/**
 * ContentView - Main content area with smooth page transitions
 */
export function ContentView({ pages, activePage }: ContentViewProps) {
  return (
    <With value={activePage}>
      {(pageId: PageId) => {
        const currentPage = pages.find(p => p.id === pageId);
        
        if (!currentPage) {
          return (
            <box 
              cssClasses={["content-view", "empty"]}
              vexpand
              hexpand
              halign={Gtk.Align.CENTER}
              valign={Gtk.Align.CENTER}
            >
              <label label={`No page found for: ${pageId}`} />
            </box>
          );
        }
        
        return (
          <box 
            cssClasses={["content-view", `page-${pageId}`]}
            orientation={Gtk.Orientation.VERTICAL}
            vexpand
            hexpand
          >
            {/* Render active page component */}
            {currentPage.component()}
          </box>
        );
      }}
    </With>
  );
}