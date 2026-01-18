import { Gtk } from "ags/gtk4";
import { Accessor, With } from "ags";
import { Page, PageId } from "../types";

interface ContentViewProps {
  pages: Page[];
  activePage: Accessor<PageId>;
  searchQuery: Accessor<string>; 
}

/**
 * ContentView - Main content area with smooth page transitions
 */
export function ContentView({ pages, activePage, searchQuery }: ContentViewProps) {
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

        const PageComponent = currentPage.component;

        // Render page inside content wrapper; pass searchQuery to searchable pages.
        return (
          <box 
            cssClasses={["content-view", `page-${pageId}`]}
            orientation={Gtk.Orientation.VERTICAL}
            vexpand
            hexpand
          >
            {/* Render active page component */}
            {currentPage.searchable ? <PageComponent {...({ searchQuery } as any)} /> : <PageComponent />}
          </box>
        );
      }}
    </With>
  );
}